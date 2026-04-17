local Lessons = require(script.Parent.Parent.Data.Lessons)
local Zones = require(script.Parent.Parent.Data.Zones)

local LessonUtils = {}

function LessonUtils.getOrderedZones()
	table.sort(Zones, function(a, b)
		return a.order < b.order
	end)

	return Zones
end

function LessonUtils.getOrderedLessons()
	local orderedLessons = {}

	for _, lesson in pairs(Lessons) do
		table.insert(orderedLessons, lesson)
	end

	table.sort(orderedLessons, function(a, b)
		return a.order < b.order
	end)

	return orderedLessons
end

function LessonUtils.getLessonById(lessonId)
	return Lessons[lessonId]
end

function LessonUtils.getZoneById(zoneId)
	for _, zone in ipairs(Zones) do
		if zone.id == zoneId then
			return zone
		end
	end

	return nil
end

return LessonUtils
