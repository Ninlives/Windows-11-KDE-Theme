/*
    SPDX-FileCopyrightText: 2021-2025 Matin Lotfaliei <matinlotfali@gmail.com>
    SPDX-FileCopyrightText: 2026 Windows Modern contributors
    SPDX-License-Identifier: GPL-3.0-or-later
*/
#include "cornerseffect.h"

namespace WindowsModern
{

KWIN_EFFECT_FACTORY_SUPPORTED(WindowsModernCornersEffect,
                              "metadata.json",
                              return WindowsModernCornersEffect::supported();)

} // namespace WindowsModern

#include "plugin.moc"
