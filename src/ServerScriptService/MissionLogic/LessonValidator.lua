local LessonValidator = {}

local function normalize(source)
	return source:gsub("\r\n", "\n"):gsub("^%s+", ""):gsub("%s+$", "")
end

local function compact(source)
	return normalize(source):gsub("%s+", "")
end

function LessonValidator.validate(lessonDefinition, submittedCode)
	local expectedAnswer = lessonDefinition.expectedAnswer
	local normalizedSubmitted = normalize(submittedCode)
	local normalizedExpected = normalize(expectedAnswer.value)
	local compactSubmitted = compact(submittedCode)
	local compactExpected = compact(expectedAnswer.value)

	if expectedAnswer.type == "exact_match" then
		return compactSubmitted == compactExpected
	end

	if expectedAnswer.type == "contains" then
		return string.find(compactSubmitted, compactExpected, 1, true) ~= nil
	end

	if expectedAnswer.type == "contains_all" then
		for _, value in ipairs(expectedAnswer.values) do
			if string.find(compactSubmitted, compact(value), 1, true) == nil then
				return false
			end
		end

		return true
	end

	if expectedAnswer.type == "pattern" then
		return string.match(normalizedSubmitted, expectedAnswer.value) ~= nil
	end

	return false
end

return LessonValidator
