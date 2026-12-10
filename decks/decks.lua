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
    calculate = function(self, card, context) -- stolen from cryptid
        if context.scaling_card then
            local other = context.card
			-- store original scaling rate
			if not other.ability.cry_scaling_info then
				other.ability.cry_scaling_info = {
					[context.scalar_value] = context.scalar,
				}
			elseif not other.ability.cry_scaling_info[context.scalar_value] then
				other.ability.cry_scaling_info[context.scalar_value] = context.scalar
			end

			-- joker scaling stuff
			local original_scalar = other.ability.cry_scaling_info[context.scalar_value]
			local new_scale = lenient_bignum(
				to_big(original_scalar)
					* (
						(
							1
							+ (
								(to_big(context.value) / to_big(original_scalar))
								^ (to_big(1) / to_big(2))
							)
						) ^ to_big(2) -- quadratic = 1, cubic = 2, quartic = 3 etc.
					)
			)
			context.scalar_table[context.scalar_value] = new_scale
        end
    end
}