if Talisman then
SMODS.Back {
    key = 'deck_of_peam',
    pos = { x = 4, y = 8 },
    config = {
    },
    loc_txt = {
        ['default'] = {
        name = 'Deck of Peam',
        text = {
            [1] = 'Start run with',
            [2] = 'a {C:dark_edition}Peculiar{} Joker'
        },
        },
        ['zh_TW'] = {
        name = '這牌組給到夯',
        text = {
            [1] = '開始時擁有',
            [2] = '{C:dark_edition}超激稀有{}小丑'
        },
        }
    },
    unlocked = true,
    discovered = true,
    no_collection = false,
    atlas = 'CustomJokers',
    apply = function(self, back)
        G.E_MANAGER:add_event(Event({
            func = function()
                play_sound('timpani')
                if #G.jokers.cards + G.GAME.joker_buffer < G.jokers.config.card_limit then
                    G.GAME.joker_buffer = G.GAME.joker_buffer + 1
                    local new_joker = SMODS.add_card({ set = 'Joker', rarity = 'sholium_peculiar' })
                    if new_joker then
                    end
                    G.GAME.joker_buffer = 0
                end
                return true
            end
        }))
    end
}
end
SMODS.Back {
    key = 'cubism',
    pos = { x = 4, y = 17 },
    config = {
    },
    loc_txt = {
        ['default'] = {
        name = 'Cubism Deck',
        text = {
            [1] = 'Linear scaling {C:attention}Jokers{}',
            [2] = 'scale {C:attention}Cubically{}'
        },
        },
        ['zh_TW'] = {
        name = '立體主義牌組',
        text = {
            [1] = '線性成長{C:attention}小丑{}',
            [2] = '以{C:attention}立方{}速度成長'
        },
        }
    },
    unlocked = true,
    discovered = true,
    no_collection = false,
    atlas = 'CustomJokers',
    calculate = function(self, card, context) -- dear cryptid your scalae doesn't work smh
		if context.scaling_card then
            local other = context.card
            other.ability.cry_scaling_info = other.ability.cry_scaling_info or {}
            local info = other.ability.cry_scaling_info

            if info[context.scalar_value] == nil then
                info[context.scalar_value] = context.scalar
            end
            info.scaled_steps = info.scaled_steps or {}
            info.scaled_steps[context.scalar_value] = (info.scaled_steps[context.scalar_value] or 0) + 1

            local original_scalar = info[context.scalar_value]
            local steps = info.scaled_steps[context.scalar_value]

            context.scalar_table[context.scalar_value] = context.scalar + original_scalar * steps
		end
    end
}