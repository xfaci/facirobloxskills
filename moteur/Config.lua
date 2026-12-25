-- Backstage.Props holds Model templates. models maps each template name to its pool size.
-- sets: one lighting setup per place in the story. clock = Lighting.ClockTime, bright = Brightness,
-- amb / out = Ambient / OutdoorAmbient, exposure = ExposureCompensation, grade = an entry of Director GRADES.
-- Indoors, keep the ambient dark and let the set's own lamps (shadows on) light the faces.
-- lights = {["Decors.Rue.Lampadaires"] = true} in a set: its lamps for every shot of the set. roles = {Baker = {"Baker", "BakerApron"}}: the rigs that
-- move their lips on the lines of a role of script.json (without an entry, the rig named like the role).
return {
    parts = {},
    models = {},
    roles = {},
    sets = {
        default = {clock = 14, bright = 2, amb = "#5F554B", out = "#8C8782"},
        day = {clock = 13, bright = 2.2, amb = "#6E7380", out = "#8A93A6", grade = "day"},
        indoor = {clock = 10, bright = 2, amb = "#34302E", out = "#4A4B52", grade = "indoor"},
        sunset = {clock = 17.6, bright = 1.5, amb = "#4A3038", out = "#8A5A50", grade = "sunset"},
        night = {clock = 22, bright = 1.4, amb = "#343B56", out = "#41485B", grade = "cold"},
        -- Outdoors with more air: sun direction (lat), sun tint (shift), sky light (diffuse, specular), soft shadows, sun rays.
        -- glow = share of the parts tagged "Glow" (windows, bulbs) that light up.
        sun = {clock = 14.2, lat = -28, bright = 2.8, exposure = 0.06, amb = "#5C564F", out = "#A8A29C", shift = "#FFEFD8",
            diffuse = 0.25, specular = 0.5, soft = 0.18, rays = {0.05, 0.6}, grade = "sun"},
        dusk = {clock = 17.4, lat = -28, bright = 2.1, exposure = 0.15, amb = "#4E4148", out = "#9A7478", shift = "#FFB26B",
            diffuse = 0.4, specular = 0.5, soft = 0.25, rays = {0.09, 0.7}, glow = 0.34, grade = "dusk"},
        moon = {clock = 0, lat = -28, bright = 1.1, exposure = 0.2, amb = "#2A2C3E", out = "#3A3F58", shift = "#B9C6F2",
            diffuse = 0.3, specular = 0.5, soft = 0.3, glow = 0.58, grade = "moon"},
        -- A room with a film light on whoever the camera looks at: key from one side, coloured rim from behind (see guides/Studio.md).
        room = {clock = 11, bright = 1.2, exposure = 0.02, amb = "#5E5560", out = "#6A606A", grade = "indoor",
            key = {"#FFEEDC", 0.8}, rim = {"#FFC45A", 2.4}},
    },
}
