// SPDX-License-Identifier: GPL-3.0-or-later
// SPDX-FileCopyrightText: 2026 Zshot contributors

#pragma once

#include <QtGlobal>

#if defined(Q_OS_WIN)
#include <windows.h>

#include <appmodel.h>

// True when Zshot runs from an MSIX package (Microsoft Store build).
// Windows then redirects the app's writes to HKCU into a private per-package
// copy, so changing a Windows setting by writing the registry has no effect
// outside the package (issue #28).
inline bool isRunningFromPackage()
{
    UINT32 length = 0;
    return GetCurrentPackageFullName(&length, nullptr) !=
           APPMODEL_ERROR_NO_PACKAGE;
}
#endif
