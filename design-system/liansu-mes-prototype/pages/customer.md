# Customer Management Page — Design Override

> Inherits all rules from `MASTER.md`. Only deviations listed below.

## Page-Specific Rules

### Layout
- **Pattern**: Stats Row → Filter Bar → Expandable Table → Pagination → Charts Row
- **Stats**: 4-column grid (Total, Enabled, Countries, Disabled)
- **Charts**: Country distribution (pie) + Status distribution (bar)

### Color Overrides
| Element | Color | Notes |
|---------|-------|-------|
| Country badge | `#EFF6FF` bg / `#1D4ED8` text | Pill-style badge |
| Enabled tag | Element Plus `success` | Green |
| Disabled tag | Element Plus `info` | Grey |
| Pie chart palette | `#3B82F6, #F59E0B, #10B981, #A855F7, #EF4444, #6366F1, #EC4899, #14B8A6` | 8-color cycle |
| Status bar (enabled) | `#10B981` | Green |
| Status bar (disabled) | `#94A3B8` | Slate |

### Icons (Element Plus Icons, no emoji)
| Stat | Icon | Color |
|------|------|-------|
| Total | `OfficeBuilding` | `#2563EB` on `#DBEAFE` |
| Enabled | `CircleCheck` | `#16A34A` on `#DCFCE7` |
| Countries | `Location` | `#D97706` on `#FEF3C7` |
| Disabled | `Calendar` | `#9333EA` on `#F3E8FF` |

### Table Expand Row
- Fields: contactPhone, email, address, country, createTime, remark
- Grid: `repeat(auto-fill, minmax(200px, 1fr))`
- Monospace values, uppercase labels

### Form Dialog
- Width: 700px
- 2-column layout (el-row :gutter="20", el-col :span="12")
- Fields: customerCode, customerName, shortName, contactPerson, contactPhone, email, address, country, sortOrder, status, remark
