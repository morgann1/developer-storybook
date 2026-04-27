--!strict

local function escape(text: string): string
	return text:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;")
end

local function applyInlineStyles(line: string): string
	-- Code spans first, since they should not be re-tokenized.
	line = line:gsub("`([^`]+)`", function(content: string)
		return `<font face="RobotoMono">{escape(content)}</font>`
	end)

	-- [label](url) — render as the label only since RichText doesn't have hyperlinks.
	line = line:gsub("%[([^%]]+)%]%(([^%)]+)%)", function(label: string, _url: string)
		return `<u>{escape(label)}</u>`
	end)

	-- **bold** and __bold__
	line = line:gsub("%*%*([^%*]+)%*%*", function(content: string)
		return `<b>{escape(content)}</b>`
	end)
	line = line:gsub("__([^_]+)__", function(content: string)
		return `<b>{escape(content)}</b>`
	end)

	-- *italic* and _italic_
	line = line:gsub("%*([^%*]+)%*", function(content: string)
		return `<i>{escape(content)}</i>`
	end)
	line = line:gsub("_([^_]+)_", function(content: string)
		return `<i>{escape(content)}</i>`
	end)

	return line
end

local function markdownToRichText(source: string): string
	local lines: { string } = {}
	for line in (source .. "\n"):gmatch("([^\n]*)\n") do
		local heading = line:match("^(#+)%s+(.+)$")
		if heading ~= nil then
			local hashes, body = line:match("^(#+)%s+(.+)$")
			local size = math.max(14, 24 - (#hashes - 1) * 2)
			table.insert(lines, `<b><font size="{size}">{escape(body :: string)}</font></b>`)
		else
			local bullet = line:match("^%s*[-*]%s+(.+)$")
			if bullet ~= nil then
				table.insert(lines, `• {applyInlineStyles(bullet)}`)
			else
				table.insert(lines, applyInlineStyles(line))
			end
		end
	end
	return table.concat(lines, "\n")
end

return markdownToRichText
