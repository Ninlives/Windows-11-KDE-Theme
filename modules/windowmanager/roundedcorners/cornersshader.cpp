/*
    SPDX-FileCopyrightText: 2021-2025 Matin Lotfaliei <matinlotfali@gmail.com>
    SPDX-FileCopyrightText: 2026 Windows Modern contributors
    SPDX-License-Identifier: GPL-3.0-or-later

    Adapted from KDE-Rounded-Corners (https://github.com/matinlotfali/KDE-Rounded-Corners):
    reuses derivative-based Y-inversion detection and offscreen UV/frame-box SDF clipping,
    recalibrated to Windows 11 26H2 Build 26300.9974 corner radii, 1 DIP surface/accent
    border strokes, DirectComposition Mica / AcrylicLuminosity / Smoke shaders, KWin 6.8
    colormanagement.glsl, and zero-seam SSD/CSD/frameless shadows.
*/
#include "cornersshader.h"

#include <core/colorspace.h>
#include <core/region.h>
#include <opengl/glshader.h>
#include <opengl/glshadermanager.h>
#include <opengl/gltexture.h>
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
uniform sampler2D u_micaSampler;
uniform vec4 modulation;

uniform vec2 u_expandedSize;
uniform vec4 u_frameRect;
uniform vec4 u_contentsRect;
uniform vec4 u_radius;
uniform vec4 u_borderColor;
uniform float u_borderThickness;
uniform vec3 u_shadowParams;
uniform float u_smokeAlpha;
uniform vec3 u_micaParams;      // (enabled, tintOpacity, activeWeight)
uniform vec3 u_micaTint;        // straight sRGB (#202020 dark / #F3F3F3 light)
uniform vec3 u_baseFrameColor;  // current static Aurorae titlebar fill
uniform vec4 u_screenUvRect;    // (u0, v0, du, dv) mapping uv -> desktop output UV

in vec2 texcoord0;
in vec2 position0;

out vec4 fragColor;

float colorLuminance(vec3 c)
{
    return dot(c, vec3(0.2126, 0.7152, 0.0722));
}

vec3 clipColor(vec3 c)
{
    float l = colorLuminance(c);
    float n = min(min(c.r, c.g), c.b);
    float x = max(max(c.r, c.g), c.b);
    if (n < 0.0 && (l - n) > 1e-5) {
        c = l + ((c - l) * l) / (l - n);
    }
    if (x > 1.0 && (x - l) > 1e-5) {
        c = l + ((c - l) * (1.0 - l)) / (x - l);
    }
    return clamp(c, 0.0, 1.0);
}

vec3 winuiMicaSample(vec2 wallUv, vec3 tint, float tintOpacity)
{
    vec3 wall = clamp(texture(u_micaSampler, clamp(wallUv, 0.0, 1.0)).rgb, 0.0, 1.0);
    float targetLum = colorLuminance(tint);
    vec3 lumShifted = clipColor(wall + (targetLum - colorLuminance(wall)));
    return mix(lumShifted, tint, tintOpacity);
}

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

// Exact two-segment piecewise-linear falloff matching window-frames.py's Aurorae
// <linearGradient> (t=0 -> 1.0, t=0.45 -> 0.30, t=1.0 -> 0.0) so straight-edge and
// reshaped bottom-corner shadows join with zero seam.
float auroraeShadowFalloff(float t)
{
    if (t <= 0.45) {
        return mix(1.0, 0.30, t / 0.45);
    }
    return mix(0.30, 0.0, (t - 0.45) / 0.55);
}

void main(void)
{
    vec2 uv = texcoord0;
    // Rotation-invariant derivative check for Wayland/DMA-BUF vs X11 Y-orientation
    // (handles 0/90/180/270-degree display transforms without false flips).
    vec2 dPosY = vec2(dFdx(position0.y), dFdy(position0.y));
    vec2 dUvY = vec2(dFdx(texcoord0.y), dFdy(texcoord0.y));
    if (dot(dPosY, dUvY) < 0.0) {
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

    // Spatially-sampled Windows 11 26H2 GPU Mica on active window titlebar/chrome:
    // samples blurred desktop wallpaper in screen space (LuminosityBlend + 0.80/0.50 TintOpacity)
    // while leaving client contentsRect (photos, videos, web, text) and caption glyphs untouched.
    if (u_micaParams.x > 0.5 && u_micaParams.z > 0.005 && shapeMask > 0.001) {
        bool insideClient = (u_contentsRect.z > 0.5 && u_contentsRect.w > 0.5)
            && (coord.x >= u_contentsRect.x && coord.x <= (u_contentsRect.x + u_contentsRect.z))
            && (coord.y >= u_contentsRect.y && coord.y <= (u_contentsRect.y + u_contentsRect.w));
        vec2 wallUv = u_screenUvRect.xy + uv * u_screenUvRect.zw;
        vec3 micaRgb = winuiMicaSample(wallUv, u_micaTint, u_micaParams.y);
        if (!insideClient && tex.a > 0.95) {
            vec3 diff = abs(tex.rgb - u_baseFrameColor);
            float maxDiff = max(diff.r, max(diff.g, diff.b));
            float bgMatch = (1.0 - smoothstep(0.025, 0.14, maxDiff)) * u_micaParams.z;
            tex.rgb = clamp(tex.rgb + (micaRgb - u_baseFrameColor) * bgMatch, 0.0, 1.0);
        } else if (tex.a > 0.001 && tex.a < 0.985) {
            float fillWeight = (1.0 - tex.a) * u_micaParams.z;
            tex = vec4(tex.rgb + micaRgb * fillWeight, tex.a + fillWeight);
        }
    }

    // Windows 11 26H2 SmokeFillColorDefault (#4D000000) dim on modal parent windows.
    if (u_smokeAlpha > 0.001 && shapeMask > 0.001) {
        tex.rgb *= (1.0 - u_smokeAlpha);
    }

    // Partition-of-unity composition: innerMask + borderBand + (1 - shapeMask) == 1.0,
    // eliminating double-AA corner notches on Aurorae top corners and double borders on CSD.
    float innerMask = shapeMask;
    float borderBand = 0.0;
    if (u_borderThickness > 0.0 && u_borderColor.a > 0.0) {
        innerMask = 1.0 - clamp(0.5 + (d + u_borderThickness) / aa, 0.0, 1.0);
        borderBand = clamp(shapeMask - innerMask, 0.0, 1.0);
    }
    vec4 borderPremul = vec4(u_borderColor.rgb * u_borderColor.a, u_borderColor.a);

    vec4 shadowOut = vec4(0.0);
    if (shapeMask < 0.999) {
        bool outsideFrame = coord.x < u_frameRect.x || coord.y < u_frameRect.y
            || coord.x > (u_frameRect.x + u_frameRect.z)
            || coord.y > (u_frameRect.y + u_frameRect.w);
        if (u_shadowParams.z > 0.5 && u_shadowParams.z < 1.5) {
            if (inRoundedQuadrant(rel, halfExtents, u_radius)) {
                float t = clamp(max(d, 0.0) / max(u_shadowParams.x, 1.0), 0.0, 1.0);
                float sAlpha = u_shadowParams.y * auroraeShadowFalloff(t);
                shadowOut = vec4(0.0, 0.0, 0.0, sAlpha);
            } else if (outsideFrame) {
                shadowOut = tex;
            }
        } else if (u_shadowParams.z >= 1.5) {
            if (outsideFrame || tex.a < 0.75) {
                shadowOut = tex;
            } else if (u_shadowParams.x > 1.0 && u_shadowParams.y > 0.0) {
                float t = clamp(max(d, 0.0) / u_shadowParams.x, 0.0, 1.0);
                float sAlpha = u_shadowParams.y * auroraeShadowFalloff(t);
                shadowOut = vec4(0.0, 0.0, 0.0, sAlpha);
            }
        }
    }

    vec4 result = tex * innerMask + borderPremul * borderBand + shadowOut * (1.0 - shapeMask);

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

float auroraeShadowFalloff(float t)
{
    if (t <= 0.45) {
        return mix(1.0, 0.30, t / 0.45);
    }
    return mix(0.30, 0.0, (t - 0.45) / 0.55);
}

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
    float alpha = u_shadowParams.y * auroraeShadowFalloff(t) * outsideMask;

    vec4 result = vec4(0.0, 0.0, 0.0, alpha) * modulation;
    result = encodingToNits(result, sourceNamedTransferFunction, sourceTransferFunctionParams.x, sourceTransferFunctionParams.y);
    result.rgb = (colorimetryTransform * vec4(result.rgb, 1.0)).rgb;
    result.rgb = doTonemapping(result.rgb);
    result = nitsToDestinationEncoding(result);
    fragColor = result;
}
)GLSL";

constexpr const char kAcrylicLuminosityFragmentShader[] = R"GLSL(#version 140
#include "sdf.glsl"
#include "colormanagement.glsl"

uniform sampler2D sampler;
uniform vec4 modulation;
uniform vec4 u_acrylicBox;
uniform vec4 u_acrylicRadius;
uniform vec4 u_acrylicTint;    // (tint.rgb, tintOpacity)
uniform vec4 u_acrylicVeil;    // (veil.rgb, veilAlpha) painted on top by window surface
uniform vec3 u_acrylicParams;  // (luminosityOpacity, noiseStrength, unused)

in vec2 texcoord0;
in vec2 position0;
out vec4 fragColor;

float colorLuminance(vec3 c)
{
    return dot(c, vec3(0.2126, 0.7152, 0.0722));
}

vec3 clipColor(vec3 c)
{
    float l = colorLuminance(c);
    float n = min(min(c.r, c.g), c.b);
    float x = max(max(c.r, c.g), c.b);
    if (n < 0.0 && (l - n) > 1e-5) {
        c = l + ((c - l) * l) / (l - n);
    }
    if (x > 1.0 && (x - l) > 1e-5) {
        c = l + ((c - l) * (1.0 - l)) / (x - l);
    }
    return clamp(c, 0.0, 1.0);
}

// Tile-free monochrome grain calibrated to WinUI NoiseAsset_256X256_PNG at 0.02 opacity.
float acrylicGrain(vec2 fragPos)
{
    vec3 magic = vec3(0.06711056, 0.00583715, 52.9829189);
    return fract(magic.z * fract(dot(floor(fragPos), magic.xy))) - 0.5;
}

void main(void)
{
    float d = sdfRoundedBox(position0, u_acrylicBox.xy, u_acrylicBox.zw, u_acrylicRadius);
    float aa = max(fwidth(d), 0.75);
    float mask = 1.0 - clamp(0.5 + d / aa, 0.0, 1.0);
    if (mask <= 0.001) {
        discard;
    }

    vec4 rawTex = texture(sampler, texcoord0);
    // Decode from source colorspace to sRGB-equivalent [0..1] when needed, then apply
    // DirectComposition IDCompositionBlendEffect(D2D1_BLEND_MODE_LUMINOSITY) + Tint + 0.02 Grain.
    vec3 backdrop = clamp(rawTex.rgb, 0.0, 1.0);
    float bLum = colorLuminance(backdrop);
    float targetLum = mix(bLum, colorLuminance(u_acrylicTint.rgb), u_acrylicParams.x);
    vec3 lumLayer = clipColor(backdrop + (targetLum - bLum));
    vec3 acrylic = mix(lumLayer, u_acrylicTint.rgb, u_acrylicTint.a);
    acrylic = clamp(acrylic + acrylicGrain(gl_FragCoord.xy) * (2.0 * u_acrylicParams.y), 0.0, 1.0);

    // Algebraically pre-compensate for the window's translucent SVG/QML background veil
    // (S * p + X * (1 - p) == acrylic) so the final composited taskbar/flyout pixel matches 26H2.
    vec3 outRgb = acrylic;
    if (u_acrylicVeil.a > 0.001 && u_acrylicVeil.a < 0.92) {
        outRgb = clamp((acrylic - u_acrylicVeil.rgb * u_acrylicVeil.a) / (1.0 - u_acrylicVeil.a), 0.0, 1.0);
    }

    vec4 result = vec4(outRgb * mask, mask) * modulation;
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
        m_locContentsRect = m_windowShader->uniformLocation("u_contentsRect");
        m_locRadius = m_windowShader->uniformLocation("u_radius");
        m_locBorderColor = m_windowShader->uniformLocation("u_borderColor");
        m_locBorderThickness = m_windowShader->uniformLocation("u_borderThickness");
        m_locShadowParams = m_windowShader->uniformLocation("u_shadowParams");
        m_locSmokeAlpha = m_windowShader->uniformLocation("u_smokeAlpha");
        m_locMicaSampler = m_windowShader->uniformLocation("u_micaSampler");
        m_locMicaParams = m_windowShader->uniformLocation("u_micaParams");
        m_locMicaTint = m_windowShader->uniformLocation("u_micaTint");
        m_locBaseFrameColor = m_windowShader->uniformLocation("u_baseFrameColor");
        m_locScreenUvRect = m_windowShader->uniformLocation("u_screenUvRect");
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

    m_acrylicShader = mgr->generateCustomShader(
        KWin::ShaderTrait::MapTexture | KWin::ShaderTrait::RoundedCorners
            | KWin::ShaderTrait::Modulate | KWin::ShaderTrait::TransformColorspace,
        QByteArray(),
        QByteArray::fromRawData(kAcrylicLuminosityFragmentShader, sizeof(kAcrylicLuminosityFragmentShader) - 1));

    if (m_acrylicShader) {
        m_acrylicLocBox = m_acrylicShader->uniformLocation("u_acrylicBox");
        m_acrylicLocRadius = m_acrylicShader->uniformLocation("u_acrylicRadius");
        m_acrylicLocTint = m_acrylicShader->uniformLocation("u_acrylicTint");
        m_acrylicLocVeil = m_acrylicShader->uniformLocation("u_acrylicVeil");
        m_acrylicLocParams = m_acrylicShader->uniformLocation("u_acrylicParams");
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
    m_windowShader->setUniform(m_locContentsRect, u.contentsRectPx);
    m_windowShader->setUniform(m_locRadius, u.cornerRadiusPx);
    m_windowShader->setUniform(m_locBorderColor,
                               QVector4D(float(u.borderColor.redF()),
                                         float(u.borderColor.greenF()),
                                         float(u.borderColor.blueF()),
                                         float(u.borderColor.alphaF())));
    m_windowShader->setUniform(m_locBorderThickness, u.borderThicknessPx);
    m_windowShader->setUniform(m_locShadowParams,
                               QVector3D(u.shadowSpreadPx, u.shadowPeakAlpha, u.shadowMode));
    m_windowShader->setUniform(m_locSmokeAlpha, u.smokeAlpha);

    const bool bindMica = u.micaEnabled && u.micaTexture != nullptr && !u.micaTexture->isNull();
    m_windowShader->setUniform(m_locMicaSampler, bindMica ? 1 : 0);
    m_windowShader->setUniform(m_locMicaParams,
                               QVector3D(bindMica ? 1.0f : 0.0f,
                                         u.micaTintOpacity,
                                         bindMica ? u.micaActiveWeight : 0.0f));
    m_windowShader->setUniform(m_locMicaTint,
                               QVector3D(float(u.micaTintColor.redF()),
                                         float(u.micaTintColor.greenF()),
                                         float(u.micaTintColor.blueF())));
    m_windowShader->setUniform(m_locBaseFrameColor,
                               QVector3D(float(u.baseFrameColor.redF()),
                                         float(u.baseFrameColor.greenF()),
                                         float(u.baseFrameColor.blueF())));
    m_windowShader->setUniform(m_locScreenUvRect, u.screenUvRect);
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

void CornersShaderManager::drawAcrylicRect(
    const QRectF &quadRenderSpace,
    const QRectF &uvNormalized,
    const AcrylicPassUniforms &u,
    const std::shared_ptr<KWin::ColorDescription> &sourceColorspace,
    const std::shared_ptr<KWin::ColorDescription> &targetColorspace,
    const KWin::Region &scissorRegion,
    bool hardwareClip) const
{
    if (!m_acrylicShader || !u.backdropTexture || u.backdropTexture->isNull()
        || quadRenderSpace.isEmpty() || u.opacity <= 0.01f) {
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

    const float x0 = float(quadRenderSpace.left());
    const float y0 = float(quadRenderSpace.top());
    const float x1 = float(quadRenderSpace.right());
    const float y1 = float(quadRenderSpace.bottom());

    const float u0 = float(uvNormalized.left());
    const float v0 = float(uvNormalized.top());
    const float u1 = float(uvNormalized.right());
    const float v1 = float(uvNormalized.bottom());

    const std::array<KWin::GLVertex2D, 6> verts = {
        KWin::GLVertex2D{QVector2D(x0, y0), QVector2D(u0, v0)},
        KWin::GLVertex2D{QVector2D(x1, y0), QVector2D(u1, v0)},
        KWin::GLVertex2D{QVector2D(x0, y1), QVector2D(u0, v1)},
        KWin::GLVertex2D{QVector2D(x1, y0), QVector2D(u1, v0)},
        KWin::GLVertex2D{QVector2D(x1, y1), QVector2D(u1, v1)},
        KWin::GLVertex2D{QVector2D(x0, y1), QVector2D(u0, v1)},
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

    glActiveTexture(GL_TEXTURE0);
    u.backdropTexture->bind();

    mgr->pushShader(m_acrylicShader.get());
    m_acrylicShader->setUniform(KWin::GLShader::Mat4Uniform::ModelViewProjectionMatrix, u.mvp);
    m_acrylicShader->setUniform(KWin::GLShader::Mat4Uniform::TextureMatrix, u.textureMatrix);
    m_acrylicShader->setUniform(KWin::GLShader::IntUniform::Sampler, 0);
    m_acrylicShader->setUniform(KWin::GLShader::Vec4Uniform::ModulationConstant,
                                QVector4D(u.opacity, u.opacity, u.opacity, u.opacity));
    m_acrylicShader->setColorspaceUniforms(
        sourceColorspace ? sourceColorspace : KWin::ColorDescription::sRGB,
        targetColorspace ? targetColorspace : KWin::ColorDescription::sRGB,
        KWin::RenderingIntent::Perceptual);
    m_acrylicShader->setUniform(m_acrylicLocBox, u.boxCenterAndHalfExtentsPx);
    m_acrylicShader->setUniform(m_acrylicLocRadius, u.cornerRadiusPx);
    m_acrylicShader->setUniform(m_acrylicLocTint,
                                QVector4D(float(u.tintColor.redF()),
                                          float(u.tintColor.greenF()),
                                          float(u.tintColor.blueF()),
                                          u.tintOpacity));
    m_acrylicShader->setUniform(m_acrylicLocVeil,
                                QVector4D(float(u.veilColor.redF()),
                                          float(u.veilColor.greenF()),
                                          float(u.veilColor.blueF()),
                                          u.veilAlpha));
    m_acrylicShader->setUniform(m_acrylicLocParams,
                                QVector3D(u.luminosityOpacity, u.noiseStrength, 0.0f));

    vbo->reset();
    vbo->setVertices(verts);
    if (hardwareClip) {
        vbo->render(scissorRegion, GL_TRIANGLES, true);
    } else {
        vbo->render(GL_TRIANGLES);
    }
    vbo->unbindArrays();

    mgr->popShader();
    u.backdropTexture->unbind();

    if (!blendWasEnabled) {
        glDisable(GL_BLEND);
    }
    if (hardwareClip && !scissorWasEnabled) {
        glDisable(GL_SCISSOR_TEST);
    }
}

} // namespace WindowsModern
