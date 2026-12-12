-- Quarto filter for the animate extension.
--
-- Converts fenced code blocks of the form
--
--     ```yaml { .animate src="drawing.svg" }
--     setup: ...
--     animation: ...
--     ```
--
-- For revealjs output (the only format that loads the animation plugin),
-- such a block is replaced by a container div that plugin.js fills with the
-- loaded SVG and its parsed YAML configuration.
--
-- For every other output format the plugin scripts are not loaded, so the
-- block used to be dumped verbatim into the output. It is now degraded to a
-- static image referencing the SVG (issue #2):
--
--     ![My custom caption](drawing.svg){.my-custom-class}
--
-- The optional `caption` attribute provides the image caption, and classes
-- other than `yaml` and `animate` are kept on the image.

local function has_class(classes, target)
    for _, class in ipairs(classes) do
        if class == target then
            return true
        end
    end
    return false
end

-- Build markdown and let pandoc parse it, so the result is correct for every
-- pandoc version and every output format.
local function to_markdown_image(src, caption, classes)
    local text = "![" .. (caption or "") .. "](" .. src .. ")"
    if #classes > 0 then
        text = text .. "{." .. table.concat(classes, " .") .. "}"
    end
    return pandoc.read(text, "markdown").blocks
end

function CodeBlock(el)
    if has_class(el.classes, "animate") then
        local src = el.attr.attributes["src"]
        if FORMAT == "revealjs" then
            return pandoc.RawBlock("html", "<div data-animate data-src=\"" .. (src or "") .. "\" ><!-- " .. el.text .. " --></div>")
        elseif src then
            local caption = el.attr.attributes["caption"]
            local classes = {}
            for _, class in ipairs(el.classes) do
                if class ~= "yaml" and class ~= "animate" then
                    table.insert(classes, class)
                end
            end
            local blocks = to_markdown_image(src, caption, classes)
            if #blocks > 0 then
                return blocks[1]
            end
            -- The markdown could not be parsed; keep things predictable by
            -- dropping the block rather than dumping the raw YAML.
            io.stderr:write("animate: could not build an image for code block: " .. tostring(src) .. "\n")
            return nil
        end
    end
end