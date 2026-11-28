local venice_parameters = { disable_thinking = true, enable_web_search = "off" }

local function between(min, max)
    return function(n)
        return n >= min and n <= max, ("Must be between %s and %s"):format(min, max)
    end
end

return {
    "olimorris/codecompanion.nvim",
    dependencies = {
        "nvim-lua/plenary.nvim",
        "nvim-treesitter/nvim-treesitter",
    },
    config = function(_, opts)
        if vim.fn.filereadable(vim.fn.stdpath("config") .. "/.env") == 1 then
            require("env").load_env()
        end

        vim.api.nvim_create_user_command("ToggleVeniceWebSearch", function()
            venice_parameters.enable_web_search = venice_parameters.enable_web_search == "on" and "off" or "on"
            vim.notify("Venice web search: " .. venice_parameters.enable_web_search)
        end, {})

        vim.api.nvim_create_user_command("ToggleVeniceReasoning", function()
            venice_parameters.disable_thinking = not venice_parameters.disable_thinking
            vim.notify("Venice reasoning: " .. (venice_parameters.disable_thinking and "off" or "on"))
        end, {})

        require("codecompanion").setup(opts)
    end,
    opts = {
        display = {
            chat = { intro_message = "Sup bruv" },
        },
        adapters = {
            http = {
                venice = function()
                    return require("codecompanion.adapters").extend("openai_compatible", {
                        name = "venice",
                        formatted_name = "Venice",
                        opts = { vision = false },
                        env = {
                            url = "https://api.venice.ai/api",
                            api_key = "VENICE_API_KEY",
                        },
                        schema = {
                            model = { default = "deepseek-v4-1-flash-1017-ultrafast" },
                            temperature = {
                                order = 2, mapping = "parameters", type = "number", optional = true,
                                default = 0.2, validate = between(0, 2),
                            },
                            max_completion_tokens = {
                                order = 3, mapping = "parameters", type = "integer", optional = true,
                                validate = function(n) return n > 0, "Must be greater than 0" end,
                            },
                            presence_penalty = {
                                order = 4, mapping = "parameters", type = "number", optional = true,
                                default = 0, validate = between(-2, 2),
                            },
                            top_p = {
                                order = 5, mapping = "parameters", type = "number", optional = true,
                                default = 0.9, validate = between(0, 1),
                            },
                            stop = {
                                order = 6, mapping = "parameters", type = "string", optional = true,
                                validate = function(s) return #s > 0, "Cannot be an empty string" end,
                            },
                            frequency_penalty = {
                                order = 8, mapping = "parameters", type = "number", optional = true,
                                default = 0, validate = between(-2, 2),
                            },
                            logit_bias = {
                                order = 10,
                                mapping = "parameters",
                                type = "map",
                                optional = true,
                                subtype_key = { type = "integer" },
                                subtype = { type = "integer", validate = between(-100, 100) },
                            },
                        },
                        handlers = {
                            -- Read the toggles for each request, including in already-open chats.
                            set_body = function()
                                return { venice_parameters = vim.deepcopy(venice_parameters) }
                            end,
                        },
                    })
                end,
            },
        },
        interactions = {
            chat = { adapter = "venice" },
            inline = { adapter = "venice" },
        },
    },
}
