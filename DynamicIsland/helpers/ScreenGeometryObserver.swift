/*
 * Atoll (DynamicIsland)
 * Copyright (C) 2024-2026 Atoll Contributors
 *
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation, either version 3 of the License, or
 * (at your option) any later version.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program. If not, see <https://www.gnu.org/licenses/>.
 */

import AppKit

/// Forwards the notifications that invalidate cached screen geometry — display parameter
/// changes, display wake and, optionally, space switches — as a single `reason`-tagged callback
/// delivered on the main queue. Observers are removed when the instance is released.
final class ScreenGeometryObserver {
    private let screenParametersObserver: NSObjectProtocol
    private let workspaceObservers: [NSObjectProtocol]

    init(observesSpaceChanges: Bool = false, onChange: @escaping (String) -> Void) {
        screenParametersObserver = NotificationCenter.default.addObserver(
            forName: NSApplication.didChangeScreenParametersNotification,
            object: nil,
            queue: .main
        ) { _ in
            onChange("screen-parameters")
        }

        let workspaceCenter = NSWorkspace.shared.notificationCenter
        var observers = [
            workspaceCenter.addObserver(
                forName: NSWorkspace.screensDidWakeNotification,
                object: nil,
                queue: .main
            ) { _ in
                onChange("screens-did-wake")
            }
        ]

        if observesSpaceChanges {
            observers.append(
                workspaceCenter.addObserver(
                    forName: NSWorkspace.activeSpaceDidChangeNotification,
                    object: nil,
                    queue: .main
                ) { _ in
                    onChange("space-changed")
                }
            )
        }

        workspaceObservers = observers
    }

    deinit {
        NotificationCenter.default.removeObserver(screenParametersObserver)
        let workspaceCenter = NSWorkspace.shared.notificationCenter
        workspaceObservers.forEach { workspaceCenter.removeObserver($0) }
    }
}
