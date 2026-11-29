/*
    SPDX-FileCopyrightText: 2021-2025 Matin Lotfaliei <matinlotfali@gmail.com>
    SPDX-FileCopyrightText: 2026 Windows Modern contributors
    SPDX-License-Identifier: GPL-3.0-or-later

    Adapted from KDE-Rounded-Corners (https://github.com/matinlotfali/KDE-Rounded-Corners):
    reuses derivative-based Y-inversion detection and offscreen UV/frame-box SDF clipping,
    recalibrated to Windows 11 26H2 Build 26300.9974 corner radii, 1 DIP surface/accent
    border strokes, KWin 6.8 colormanagement.glsl, and non-duplicating SSD/CSD/frameless shadows.
*/
#include "cornersshader.h"

#include <core/colorspace.h>
#include <core/region.h>
#include <opengl/glshader.h>
#include <opengl/glshadermanager.h>
#include <opengl/glvertexbuffer.h>

#include <epoxy/gl.h>
#include <array>

namespace WindowsModern
{

namespace
{

constexpr const char kWindowFragmentShader[] = R"GLSL(#version 140
#include "sdf.glsl"
#include "saturation.glsl"
#include "colormanagement.glsl"

uniform sampler2D sampler;
uniform vec4 modulation;

uniform vec2 u_expandedSize;
uniform vec4 u_frameRect;
uniform vec4 u_radius;
uniform vec4 u_borderColor;
uniform float u_borderThickness;
uniform vec3 u_shadowParams;

in vec2 texcoord0;
in vec2 position0;

out vec4 fragColor;

bool inRoundedQuadrant(vec2 rel, vec2 halfExtents, vec4 radius)
{
    bool topLeft = (radius.x > 0.5)
        && (rel.x < -halfExtents.x + radius.x)
        && (rel.y < -halfExtents.y + radius.x);
    bool topRight = (radius.y > 0.5)
        && (rel.x > halfExtents.x - radius.y)
        && (rel.y < -halfExtents.y + radius.y);
    bool bottomLeft = (radius.z > 0.5)
        && (rel.x < -halfExtents.x + radius.z)
        && (rel.y > halfExtents.y - radius.z);
    bool bottomRight = (radius.w > 0.5)
        && (rel.x > halfExtents.x - radius.w)
        && (rel.y > halfExtents.y - radius.w);
    return topLeft || topRight || bottomLeft || bottomRight;
}

void main(void)
{
    vec2 uv = texcoord0;
    // Detect Wayland/DMA-BUF vs X11 texture Y-orientation directly from screen-space derivatives
    // (adapted from matinlotfali/KDE-Rounded-Corners shapecorners_qt6_core.frag).
    if (dFdy(position0.y) * dFdy(texcoord0.y) < 0.0) {
        uv.y = 1.0 - texcoord0.y;
    }

    vec2 coord = uv * u_expandedSize;
    vec2 center = u_frameRect.xy + 0.5 * u_frameRect.zw;
    vec2 halfExtents = 0.5 * u_frameRect.zw;
    vec2 rel = coord - center;

    float d = sdfRoundedBox(coord, center, halfExtents, u_radius);
    float aa = max(fwidth(d), 0.75);
    float shapeMask = 1.0 - clamp(0.5 + d / aa, 0.0, 1.0);

    vec4 tex = texture(sampler, texcoord0);

    // 1 DIP surface/accent border on the exact outer rim (-u_borderThickness <= d <= 0),
    // coinciding 1:1 with Aurorae's 1px border on top/sides while rounding bottom corners
    // and framing CSD / frameless windows without double strokes.
    float borderWeight = 0.0;
    if (u_borderThickness > 0.0 && u_borderColor.a > 0.0) {
        float innerMask = 1.0 - clamp(0.5 + (d + u_borderThickness) / aa, 0.0, 1.0);
        borderWeight = clamp(shapeMask - innerMask, 0.0, 1.0);
    }
    vec4 borderPremul = vec4(u_borderColor.rgb * u_borderColor.a, u_borderColor.a);
    float borderRatio = shapeMask > 1e-4 ? clamp(borderWeight / shapeMask, 0.0, 1.0) : 0.0;
    vec4 windowOut = mix(tex, borderPremul, borderRatio) * shapeMask;

    // Exterior shadow handling without duplicating existing SSD or CSD shadows:
    // mode 1.0 (SSD Aurorae): preserve straight-edge & top-corner shadow, reshape square bottom corners.
    // mode 2.0 (CSD): preserve client's exterior shadow outside frameRect, clip square interior corners.
    vec4 shadowOut = vec4(0.0);
    if (shapeMask < 0.999) {
        bool outsideFrame = coord.x < u_frameRect.x || coord.y < u_frameRect.y
            || coord.x > (u_frameRect.x + u_frameRect.z)
            || coord.y > (u_frameRect.y + u_frameRect.w);
        if (u_shadowParams.z > 0.5 && u_shadowParams.z < 1.5) {
            if (inRoundedQuadrant(rel, halfExtents, u_radius)) {
                float t = clamp(max(d, 0.0) / max(u_shadowParams.x, 1.0), 0.0, 1.0);
                float sAlpha = u_shadowParams.y * pow(1.0 - t, 2.01);
                shadowOut = vec4(0.0, 0.0, 0.0, sAlpha);
            } else if (outsideFrame) {
                shadowOut = tex;
            }
        } else if (u_shadowParams.z >= 1.5) {
            if (outsideFrame || tex.a < 0.75) {
                shadowOut = tex;
            } else if (u_shadowParams.x > 1.0 && u_shadowParams.y > 0.0) {
                float t = clamp(max(d, 0.0) / u_shadowParams.x, 0.0, 1.0);
                float sAlpha = u_shadowParams.y * pow(1.0 - t, 2.25);
                shadowOut = vec4(0.0, 0.0, 0.0, sAlpha);
            }
        }
    }

    vec4 result = windowOut + shadowOut * (1.0 - shapeMask);

    result = encodingToNits(result, sourceNamedTransferFunction, sourceTransferFunctionParams.x, sourceTransferFunctionParams.y);
    result.rgb = (colorimetryTransform * vec4(result.rgb, 1.0)).rgb;
    result = adjustSaturation(result);
    result *= modulation;
    result.rgb = doTonemapping(result.rgb);
    result = nitsToDestinationEncoding(result);
    fragColor = result;
}
)GLSL";

constexpr const char kFramelessShadowFragmentShader[] = R"GLSL(#version 140
#include "sdf.glsl"
#include "colormanagement.glsl"

uniform vec4 modulation;
uniform vec4 u_shadowFrameBox;
uniform vec4 u_shadowRadius;
uniform vec3 u_shadowParams;

in vec2 position0;
out vec4 fragColor;

void main(void)
{
    vec2 center = u_shadowFrameBox.xy;
    vec2 halfExtents = u_shadowFrameBox.zw;

    // Cut out the window's own rounded interior so zero overdraw occurs inside opaque clients.
    float dWin = sdfRoundedBox(position0, center, halfExtents, u_shadowRadius);
    float aa = max(fwidth(dWin), 0.75);
    float outsideMask = clamp(0.5 + dWin / aa, 0.0, 1.0);
    if (outsideMask <= 0.001) {
        discard;
    }

    // Subtle downward key-light offset matching Windows 11 26H2 ThemeShadow elevation.
    vec2 shadowCenter = center + vec2(0.0, u_shadowParams.z);
    float dShadow = sdfRoundedBox(position0, shadowCenter, halfExtents, u_shadowRadius);
    float t = clamp(max(dShadow, 0.0) / max(u_shadowParams.x, 1.0), 0.0, 1.0);
    float alpha = u_shadowParams.y * pow(1.0 - t, 2.15) * outsideMask;

    vec4 result = vec4(0.0, 0.0, 0.0, alpha) * modulation;
    result = encodingToNits(result, sourceNamedTransferFunction, sourceTransferFunctionParams.x, sourceTransferFunctionParams.y);
    result.rgb = (colorimetryTransform * vec4(result.rgb, 1.0)).rgb;
    result.rgb = doTonemapping(result.rgb);
    result = nitsToDestinationEncoding(result);
    fragColor = result;
}
)GLSL";

} // namespace

CornersShaderManager::CornersShaderManager()
{
    auto *mgr = KWin::ShaderManager::instance();
    if (!mgr) {
        return;
    }

    m_windowShader = mgr->generateCustomShader(
        KWin::ShaderTrait::MapTexture | KWin::ShaderTrait::RoundedCorners
            | KWin::ShaderTrait::Modulate | KWin::ShaderTrait::AdjustSaturation
            | KWin::ShaderTrait::TransformColorspace,
        QByteArray(),
        QByteArray::fromRawData(kWindowFragmentShader, sizeof(kWindowFragmentShader) - 1));

    if (m_windowShader) {
        m_locExpandedSize = m_windowShader->uniformLocation("u_expandedSize");
        m_locFrameRect = m_windowShader->uniformLocation("u_frameRect");
        m_locRadius = m_windowShader->uniformLocation("u_radius");
        m_locBorderColor = m_windowShader->uniformLocation("u_borderColor");
        m_locBorderThickness = m_windowShader->uniformLocation("u_borderThickness");
        m_locShadowParams = m_windowShader->uniformLocation("u_shadowParams");
    }

    m_shadowShader = mgr->generateCustomShader(
        KWin::ShaderTrait::RoundedCorners | KWin::ShaderTrait::Modulate
            | KWin::ShaderTrait::TransformColorspace,
        QByteArray(),
        QByteArray::fromRawData(kFramelessShadowFragmentShader, sizeof(kFramelessShadowFragmentShader) - 1));

    if (m_shadowShader) {
        m_shadowLocFrameBox = m_shadowShader->uniformLocation("u_shadowFrameBox");
        m_shadowLocRadius = m_shadowShader->uniformLocation("u_shadowRadius");
        m_shadowLocParams = m_shadowShader->uniformLocation("u_shadowParams");
    }
}

CornersShaderManager::~CornersShaderManager() = default;

bool CornersShaderManager::isValid() const
{
    return m_windowShader != nullptr;
}

KWin::GLShader *CornersShaderManager::windowShader() const
{
    return m_windowShader.get();
}

void CornersShaderManager::applyWindowUniforms(const WindowCornerUniforms &u) const
{
    if (!m_windowShader) {
        return;
    }
    auto *mgr = KWin::ShaderManager::instance();
    mgr->pushShader(m_windowShader.get());
    m_windowShader->setUniform(m_locExpandedSize, u.expandedSizePx);
    m_windowShader->setUniform(m_locFrameRect, u.frameRectPx);
    m_windowShader->setUniform(m_locRadius, u.cornerRadiusPx);
    m_windowShader->setUniform(m_locBorderColor,
                               QVector4D(float(u.borderColor.redF()),
                                         float(u.borderColor.greenF()),
                                         float(u.borderColor.blueF()),
                                         float(u.borderColor.alphaF())));
    m_windowShader->setUniform(m_locBorderThickness, u.borderThicknessPx);
    m_windowShader->setUniform(m_locShadowParams,
                               QVector3D(u.shadowSpreadPx, u.shadowPeakAlpha, u.shadowMode));
    mgr->popShader();
}

void CornersShaderManager::drawFramelessShadow(
    const QRectF &quadLocalScaled,
    const FramelessShadowUniforms &u,
    const std::shared_ptr<KWin::ColorDescription> &targetColorspace,
    const KWin::Region &scissorRegion,
    bool hardwareClip) const
{
    if (!m_shadowShader || quadLocalScaled.isEmpty() || u.shadowParams.y() <= 0.001f || u.windowOpacity <= 0.01f) {
        return;
    }
    if (hardwareClip && scissorRegion.isEmpty()) {
        return;
    }
    auto *vbo = KWin::GLVertexBuffer::streamingBuffer();
    auto *mgr = KWin::ShaderManager::instance();
    if (!vbo || !mgr) {
        return;
    }

    const float x0 = float(quadLocalScaled.left());
    const float y0 = float(quadLocalScaled.top());
    const float x1 = float(quadLocalScaled.right());
    const float y1 = float(quadLocalScaled.bottom());

    const std::array<QVector2D, 6> verts = {
        QVector2D(x0, y0),
        QVector2D(x1, y0),
        QVector2D(x0, y1),
        QVector2D(x1, y0),
        QVector2D(x1, y1),
        QVector2D(x0, y1),
    };

    const GLboolean scissorWasEnabled = glIsEnabled(GL_SCISSOR_TEST);
    if (hardwareClip && !scissorWasEnabled) {
        glEnable(GL_SCISSOR_TEST);
    }

    const GLboolean blendWasEnabled = glIsEnabled(GL_BLEND);
    if (!blendWasEnabled) {
        glEnable(GL_BLEND);
    }
    glBlendFunc(GL_ONE, GL_ONE_MINUS_SRC_ALPHA);

    mgr->pushShader(m_shadowShader.get());
    m_shadowShader->setUniform(KWin::GLShader::Mat4Uniform::ModelViewProjectionMatrix, u.mvp);
    m_shadowShader->setUniform(KWin::GLShader::Vec4Uniform::ModulationConstant,
                               QVector4D(u.windowOpacity, u.windowOpacity, u.windowOpacity, u.windowOpacity));
    m_shadowShader->setColorspaceUniforms(
        KWin::ColorDescription::sRGB,
        targetColorspace ? targetColorspace : KWin::ColorDescription::sRGB,
        KWin::RenderingIntent::Perceptual);
    m_shadowShader->setUniform(m_shadowLocFrameBox, u.frameCenterAndHalfExtentsPx);
    m_shadowShader->setUniform(m_shadowLocRadius, u.cornerRadiusPx);
    m_shadowShader->setUniform(m_shadowLocParams, u.shadowParams);

    vbo->reset();
    vbo->setVertices(verts);
    if (hardwareClip) {
        vbo->render(scissorRegion, GL_TRIANGLES, true);
    } else {
        vbo->render(GL_TRIANGLES);
    }
    vbo->unbindArrays();

    mgr->popShader();

    if (!blendWasEnabled) {
        glDisable(GL_BLEND);
    }
    if (hardwareClip && !scissorWasEnabled) {
        glDisable(GL_SCISSOR_TEST);
    }
}

} // namespace WindowsModern
