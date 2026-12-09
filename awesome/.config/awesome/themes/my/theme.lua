--{{{ Main

local awful = require("awful")

theme = {}

home = os.getenv("HOME")
config = awful.util.getdir("config")
shared = "/usr/share/awesome"

if not awful.util.file_readable(shared .. "/icons/awesome16.png") then
	shared = "/usr/share/local/awesome"
end

sharedicons = shared .. "/icons"
sharedthemes = shared .. "/themes"
themes = config .. "/themes"
themename = "/my"

if not awful.util.file_readable(themes .. themename .. "/theme.lua") then
	themes = sharedthemes
end

themedir = themes .. themename

-- Wallpaper directory
wallpaper_dir = themedir .. "/wallpapers"

-- Available wallpapers
local wallpapers = {
	wallpaper_dir .. "/wisp1.png",
	wallpaper_dir .. "/wisp2.png",
	wallpaper_dir .. "/wisp3.png",
	wallpaper_dir .. "/xvii.png",
	wallpaper_dir .. "/cynic.png",
	wallpaper_dir .. "/kyrr.png",
	wallpaper_dir .. "/solus.png",
	wallpaper_dir .. "/vera.png",
	wallpaper_dir .. "/background.jpg",
}

-- Select a random wallpaper
math.randomseed(os.time() + math.floor(os.clock() * 100000))

local selected = wallpapers[math.random(1, #wallpapers)]

-- Verify selected wallpaper exists
if awful.util.file_readable(selected) then
	theme.wallpaper = selected
else
	theme.wallpaper = themedir .. "/background.jpg"
end

print("========== WALLPAPER ==========")
print("Theme directory: " .. themedir)
print("Wallpaper directory: " .. wallpaper_dir)
print("Selected wallpaper: " .. theme.wallpaper)
print("===============================")

--}}}

-- Font
theme.font = "sans 8"

-- Monochrome palette
theme.bg_normal = "#000000"
theme.bg_focus = "#303030"
theme.bg_urgent = "#6e706e"
theme.bg_minimize = "#202020"

theme.fg_normal = "#a0a0a0"
theme.fg_focus = "#ffffff"
theme.fg_urgent = "#ffffff"
theme.fg_minimize = "#707070"

-- Borders
theme.border_width = 1
theme.border_normal = "#080808"
theme.border_focus = "#707070"
theme.border_marked = "#a0a0a0"

-- Taglist
theme.taglist_squares_sel = themedir .. "/taglist/squarefw.png"
theme.taglist_squares_unsel = themedir .. "/taglist/squarew.png"

-- Tasklist
theme.tasklist_floating_icon = themedir .. "/tasklist/floatingw.png"

-- Menu
theme.menu_submenu_icon = themedir .. "/submenu.png"
theme.menu_height = "15"
theme.menu_width = "100"

-- Titlebar buttons
theme.titlebar_close_button_normal = themedir .. "/titlebar/close_normal.png"
theme.titlebar_close_button_focus = themedir .. "/titlebar/close_focus.png"

theme.titlebar_ontop_button_normal_inactive = themedir .. "/titlebar/ontop_normal_inactive.png"
theme.titlebar_ontop_button_focus_inactive = themedir .. "/titlebar/ontop_focus_inactive.png"
theme.titlebar_ontop_button_normal_active = themedir .. "/titlebar/ontop_normal_active.png"
theme.titlebar_ontop_button_focus_active = themedir .. "/titlebar/ontop_normal_active.png"

theme.titlebar_sticky_button_normal_inactive = themedir .. "/titlebar/sticky_normal_inactive.png"
theme.titlebar_sticky_button_focus_inactive = themedir .. "/titlebar/sticky_focus_inactive.png"
theme.titlebar_sticky_button_normal_active = themedir .. "/titlebar/sticky_normal_active.png"
theme.titlebar_sticky_button_focus_active = themedir .. "/titlebar/sticky_normal_active.png"

theme.titlebar_floating_button_normal_inactive = themedir .. "/titlebar/floating_normal_inactive.png"
theme.titlebar_floating_button_focus_inactive = themedir .. "/titlebar/floating_focus_inactive.png"
theme.titlebar_floating_button_normal_active = themedir .. "/titlebar/floating_normal_active.png"
theme.titlebar_floating_button_focus_active = themedir .. "/titlebar/floating_normal_active.png"

theme.titlebar_maximized_button_normal_inactive = themedir .. "/titlebar/maximized_normal_inactive.png"
theme.titlebar_maximized_button_focus_inactive = themedir .. "/titlebar/maximized_focus_inactive.png"
theme.titlebar_maximized_button_normal_active = themedir .. "/titlebar/maximized_normal_active.png"
theme.titlebar_maximized_button_focus_active = themedir .. "/titlebar/maximized_focus_active.png"

-- Layout icons
theme.layout_fairh = themedir .. "/layouts/fairhw.png"
theme.layout_fairv = themedir .. "/layouts/fairvw.png"
theme.layout_floating = themedir .. "/layouts/floatingw.png"
theme.layout_magnifier = themedir .. "/layouts/magnifierw.png"
theme.layout_max = themedir .. "/layouts/maxw.png"
theme.layout_fullscreen = themedir .. "/layouts/fullscreenw.png"
theme.layout_tilebottom = themedir .. "/layouts/tilebottomw.png"
theme.layout_tileleft = themedir .. "/layouts/tileleftw.png"
theme.layout_tile = themedir .. "/layouts/tilew.png"
theme.layout_tiletop = themedir .. "/layouts/tiletopw.png"
theme.layout_spiral = themedir .. "/layouts/spiralw.png"
theme.layout_dwindle = themedir .. "/layouts/dwindlew.png"

-- Awesome icon
theme.awesome_icon = themedir .. "/awesome16.png"

return theme
