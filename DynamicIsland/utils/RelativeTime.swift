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

import Foundation

extension Date {
    /// Localized "time ago" label used by history lists: "Just now", "5m ago", "3h ago", "2d ago".
    func timeAgoDescription(relativeTo reference: Date = Date()) -> String {
        let interval = reference.timeIntervalSince(self)

        if interval < 60 {
            return String(localized: "Just now")
        }
        if interval < 3600 {
            let minutes = Int(interval / 60)
            return String(localized: "\(minutes)m ago")
        }
        if interval < 86400 {
            let hours = Int(interval / 3600)
            return String(localized: "\(hours)h ago")
        }
        let days = Int(interval / 86400)
        return String(localized: "\(days)d ago")
    }
}
