-- untiered weapons

SMODS.Joker{ --mace
    key = "mace",
    config = {
        extra = {
        }
    },
    loc_txt = {
        ['name'] = 'Mace',
        ['text'] = {
            [1] = 'This Joker gives {X:red,C:white}X0.6{} Mult',
            [2] = 'for each {C:attention}rank difference{} between',
            [3] = 'the {C:attention}highest{} and {C:attention}lowest{} scoring card',
            [4] = 'contained in played hand'
        },
        ['unlock'] = {
            [1] = 'Unlocked by default.'
        }
    },
    pos = {
        x = 2,
        y = 10 -- WHHAT LMFAO
    },
    display_size = {
        w = 71 * 1, 
        h = 95 * 1
    },
    cost = 6,
    rarity = 2,
    blueprint_compat = true,
    eternal_compat = true,
    perishable_compat = true,
    unlocked = true,
    discovered = true,
    atlas = 'CustomJokers',

    calculate = function(self, card, context)
        if context.joker_main then
            local low, high = context.scoring_hand[1].base.nominal, context.scoring_hand[1].base.nominal
            for k, v in ipairs(context.scoring_hand) do
                if v.base.nominal < low then
                    low = v.base.nominal
                elseif v.base.nominal > high then
                    high = v.base.nominal
                end
            end
            if high - low > 0 then
                return {
                    Xmult = lenient_bignum(0.6) * lenient_bignum((high - low) or 0)
                }
            else
                return {
                    Xmult = 0,
                    card_eval_status_text(card, "extra", nil, nil, nil, { message = "X0 Mult", colour = G.C.RED })
                }
            end
        end
    end

}

SMODS.Joker{ --Trident
    key = "trident",
    config = {
        extra = {
            levels0 = 3
        }
    },
    loc_txt = {
        ['name'] = 'Trident',
        ['text'] = {
            [1] = 'Increase level of',
            [2] = 'played {C:attention}poker hand{}',
            [3] = 'if played hand contains',
            [4] = '{C:attention}Three of a Kind{}'
        },
        ['unlock'] = {
            [1] = 'Unlocked by default.'
        }
    },
    pos = {
        x = 1,
        y = 10
    },
    display_size = {
        w = 71 * 1, 
        h = 95 * 1
    },
    cost = 6,
    rarity = 2,
    blueprint_compat = true,
    eternal_compat = true,
    perishable_compat = true,
    unlocked = true,
    discovered = true,
    atlas = 'CustomJokers',
    
    calculate = function(self, card, context)
        if context.cardarea == G.jokers and context.before  then
            if next(context.poker_hands["Three of a Kind"]) then
                local target_hand = (context.scoring_name or "High Card")
                return {
                    level_up = true,
                    message = localize('k_level_up_ex')
                }
            end
        end
    end
}
SMODS.Joker{ --bow
    key = "bow",
    config = {
        extra = {
            played = 0,
            req = 3,
            xmult = 2
        }
    },
    loc_txt = {
        ['name'] = 'Bow',
        ['text'] = {
            [1] = '{X:red,C:white}X#3#{} Mult',
            [2] = 'every {C:attention}#2#{} hands {C:inactive}(#1#){}'
        },
        ['unlock'] = {
            [1] = 'Unlocked by default.'
        }
    },
    pos = {
        x = 0,
        y = 14
    },
    display_size = {
        w = 71 * 1, 
        h = 95 * 1
    },
    cost = 4,
    rarity = 1,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = true,
    perishable_compat = true,
    unlocked = true,
    discovered = true,
    atlas = 'CustomJokers',
    
    loc_vars = function(self, info_queue, card)
        
        return {vars = {card.ability.extra.played, card.ability.extra.req, card.ability.extra.xmult}}
    end,
    
    calculate = function(self, card, context)
        if context.cardarea == G.jokers and context.joker_main  then
            card.ability.extra.played = (card.ability.extra.played) + 1
            if to_big(card.ability.extra.played) >= to_big(card.ability.extra.req) then
                return {
                   Xmult = lenient_bignum(card.ability.extra.xmult)
                }
            end
        end
        if context.after and context.cardarea == G.jokers  and not context.blueprint then
            if to_big(card.ability.extra.played) >= to_big(card.ability.extra.req) then
                return {
                    func = function()
                        card.ability.extra.played = 0
                        return true
                    end
                }
            end
        end
        if context.forcetrigger then
            return {
                Xmult = lenient_bignum(card.ability.extra.xmult)
            }
        end
    end
}
SMODS.Joker{ --Fishing rod
    key = "fishingrod",
    config = {
        extra = {
        }
    },
    loc_txt = {
        ['name'] = 'Fishing rod',
        ['text'] = {
            [1] = 'Create a random consumable',
            [2] = 'when {C:attention}Blind{} is selected'
        },
        ['unlock'] = {
            [1] = 'Unlocked by default.'
        }
    },
    pos = {
        x = 1, y = 14 -- 514
    },
    display_size = {
        w = 71 * 1, 
        h = 95 * 1
    },
    cost = 4,
    rarity = 1,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = true,
    perishable_compat = true,
    unlocked = true,
    discovered = true,
    atlas = 'CustomJokers',
    
    calculate = function(self, card, context)
        if context.setting_blind or context.forcetrigger then
            return {
                func = function()
                    
                    for i = 1, math.min(1, G.consumeables.config.card_limit - #G.consumeables.cards) do
                        G.E_MANAGER:add_event(Event({
                            trigger = 'after',
                            delay = 0.4,
                            func = function()
                                play_sound('timpani')
                                local sets = {'Tarot', 'Planet', 'Spectral'}
                                local random_set = pseudorandom_element(sets, 'random_consumable_set')
                                SMODS.add_card({ set = random_set, soulable = true, })                            
                                card:juice_up(0.3, 0.5)
                                return true
                            end
                        }))
                    end
                    delay(0.6)
                    
                    if created_consumable then
                        card_eval_status_text(context.blueprint_card or card, 'extra', nil, nil, nil, {message = localize('k_plus_consumable'), colour = G.C.PURPLE})
                    end
                    return true
                end
            }
        end
    end
}

-- misc

SMODS.Joker{ --Cobblestone Generator
    key = "cobble",
    config = {
        extra = {
            chipsmod = 6,
            chips = 0
        }
    },
    loc_txt = {
        ['name'] = 'Cobblestone Generator',
        ['text'] = {
            [1] = 'This Joker gains {C:blue}+#1#{} Chips',
            [2] = 'if played hand contains both scoring',
            [3] = '{C:diamonds}light suited{} and {C:clubs}dark suited{} cards',
            [4] = '{C:inactive}(Currently {}{C:blue}+#2#{}{C:inactive} Chips){}'
        },
        ['unlock'] = {
            [1] = 'Unlocked by default.'
        }
    },
    pos = {
        x = 0,
        y = 10
    },
    display_size = {
        w = 71 * 1, 
        h = 95 * 1
    },
    cost = 4,
    rarity = 1,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = true,
    perishable_compat = false,
    unlocked = true,
    discovered = true,
    atlas = 'CustomJokers',
    
    loc_vars = function(self, info_queue, card)
        
        return {vars = {card.ability.extra.chipsmod, card.ability.extra.chips}}
    end,
    
    calculate = function(self, card, context)
        if context.before and context.cardarea == G.jokers  and not context.blueprint then
            if ((function()
                local count = 0
                for _, playing_card in pairs(context.scoring_hand or {}) do
                    if playing_card:is_suit("Spades") or playing_card:is_suit("Clubs") then
                        count = count + 1
                    end
                end
                return count >= 1
            end)() and (function()
                local count = 0
                for _, playing_card in pairs(context.scoring_hand or {}) do
                    if playing_card:is_suit("Hearts") or playing_card:is_suit("Diamonds") then
                        count = count + 1
                    end
                end
                return count >= 1
            end)()) then
                return {
                    func = function()
                        SMODS.scale_card(card, {
                            ref_table = card.ability.extra,
                            ref_value = "chips",
                            scalar_value = "chipsmod",
                            message_colour = G.C.BLUE
                        })
                    end
                }
            end
        end
        if context.cardarea == G.jokers and context.joker_main  then
            return {
                chips = lenient_bignum(card.ability.extra.chips)
            }
        end
        if context.forcetrigger then
            return {
                func = function()
                    SMODS.scale_card(card, {
                        ref_table = card.ability.extra,
                        ref_value = "chips",
                        scalar_value = "chipsmod",
                        no_message = true
                    })
                end,
                chips = lenient_bignum(card.ability.extra.chips)
            }
        end
    end
}


SMODS.Joker{ --Low Tier 1
    key = "lowtier1",
    config = {
        extra = {
            repetitions0 = 2
        }
    },
    loc_txt = {
        ['name'] = 'Low Tier 1',
        ['text'] = {
            [1] = 'Retrigger each played {C:attention}Ace{} twice'
        },
        ['unlock'] = {
            [1] = 'Unlocked by default.'
        }
    },
    pos = {
        x = 1,
        y = 13
    },
    display_size = {
        w = 71 * 1, 
        h = 95 * 1
    },
    cost = 6,
    rarity = 2,
    blueprint_compat = true,
    eternal_compat = true,
    perishable_compat = true,
    unlocked = true,
    discovered = true,
    atlas = 'CustomJokers',
    
    calculate = function(self, card, context)
        if context.repetition and context.cardarea == G.play  then
            if context.other_card:get_id() == 14 then
                return {
                    repetitions = 2,
                    message = localize('k_again_ex')
                }
            end
        end
    end
}

SMODS.Joker{ --High Tier 1
    key = "hightier1",
    config = {
        extra = {
            chips0 = 50,
            mult0 = 10,
            xmult0 = 1.5
        }
    },
    loc_txt = {
        ['name'] = 'High Tier 1',
        ['text'] = {
            [1] = 'Each played {C:attention}Ace{} counts as having',
            [2] = 'all non {C:dark_edition}Negative{} vanilla editions'
        },
        ['unlock'] = {
            [1] = 'Unlocked by default.'
        }
    },
    pos = {
        x = 2,
        y = 13
    },
    display_size = {
        w = 71 * 1, 
        h = 95 * 1
    },
    cost = 8,
    rarity = 3,
    blueprint_compat = true,
    eternal_compat = true,
    perishable_compat = true,
    unlocked = true,
    discovered = true,
    atlas = 'CustomJokers',
    
    calculate = function(self, card, context)
        if context.individual and context.cardarea == G.play  then
            if context.other_card:get_id() == 14 then
                return {
                    chips = 50,
                    extra = {
                        mult = 10,
                        extra = {
                            Xmult = 1.5
                        }
                    }
                }
            end
        end
    end
}

SMODS.Joker{ --Solo
    key = "solo",
    config = {
        extra = {
            mult_mod = 3,
            mult = 0,
            odds = 2
        }
    },
    loc_txt = {
        ['name'] = '1v1',
        ['text'] = {
            [1] = '{C:green}#3# in #4#{} chance for',
            [2] = 'this Joker to gain {C:red}+#1#{} Mult',
            [3] = 'if played hand is {C:attention}High Card{}',
            [4] = '{C:inactive}(Currently {}{C:red}+#2#{}{C:inactive} Mult){}'
        },
        ['unlock'] = {
            [1] = 'Unlocked by default.'
        }
    },
    pos = {
        x = 5,
        y = 12
    },
    display_size = {
        w = 71 * 1, 
        h = 95 * 1
    },
    cost = 4,
    rarity = 1,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = true,
    perishable_compat = false,
    unlocked = true,
    discovered = true,
    atlas = 'CustomJokers',
    
    loc_vars = function(self, info_queue, card)
        
        local new_numerator, new_denominator = SMODS.get_probability_vars(card, 1, card.ability.extra.odds, 'j_sholium_solo') 
        return {vars = {card.ability.extra.mult_mod, card.ability.extra.mult, new_numerator, new_denominator}}
    end,
    
    calculate = function(self, card, context)
        if context.before and context.cardarea == G.jokers  and not context.blueprint then
            if context.scoring_name == "High Card" then
                if SMODS.pseudorandom_probability(card, 'group_0_5482c4ab', 1, card.ability.extra.odds, 'j_sholium_solo', false) then
                    return {
                        func = function()
                            SMODS.scale_card(card, {
                                ref_table = card.ability.extra,
                                ref_value = "mult",
                                scalar_value = "mult_mod",
                                message_colour = G.C.RED
                            })
                        end
                    }
                end
            end
        end
        if context.cardarea == G.jokers and context.joker_main  then
            return {
                mult = lenient_bignum(card.ability.extra.mult)
            }
        end
        if context.forcetrigger then
            return {
                func = function()
                    SMODS.scale_card(card, {
                        ref_table = card.ability.extra,
                        ref_value = "mult",
                        scalar_value = "mult_mod",
                        no_message = true
                    })
                end,
                mult = lenient_bignum(card.ability.extra.mult)
            }
        end
    end
}


SMODS.Joker{ --Party
    key = "party",
    config = {
        extra = {
            chips = 0,
            chipsmod = 3
        }
    },
    loc_txt = {
        ['name'] = 'Party',
        ['text'] = {
            [1] = 'If the total amount of played and scoring cards',
            [2] = '{C:attention}exceeds{} that of owned Jokers,',
            [3] = 'This Joker gains {C:blue}#2#x{} the amount of',
            [4] = 'owned Jokers to {C:blue}Chips{}',
            [5] = '{C:inactive}(Currently {}{C:blue}+#1#{}{C:inactive} Chips){}'
        },
        ['unlock'] = {
            [1] = 'Unlocked by default.'
        }
    },
    pos = {
        x = 6,
        y = 12
    },
    display_size = {
        w = 71 * 1, 
        h = 95 * 1
    },
    cost = 4,
    rarity = 1,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = true,
    perishable_compat = false,
    unlocked = true,
    discovered = true,
    atlas = 'CustomJokers',
    
    loc_vars = function(self, info_queue, card)
        
        return {vars = {card.ability.extra.chips, card.ability.extra.chipsmod}}
    end,
    
    calculate = function(self, card, context)
        if context.before and context.cardarea == G.jokers  and not context.blueprint then
            if to_big(#context.scoring_hand) > to_big(#(G.jokers and G.jokers.cards or {})) then
                return {
                    func = function()
                        SMODS.scale_card(card, {
                            ref_table = card.ability.extra,
                            ref_value = "chips",
                            scalar_value = "chipsmod",
                            scalar_factor = #(G.jokers and G.jokers.cards or {}),
                            message_colour = G.C.BLUE
                        })
                    end,
                }
            end
        end
        if context.cardarea == G.jokers and context.joker_main  then
            return {
                chips = lenient_bignum(card.ability.extra.chips)
            }
        end
        if context.forcetrigger then
            return {
                func = function()
                    SMODS.scale_card(card, {
                        ref_table = card.ability.extra,
                        ref_value = "chips",
                        scalar_value = "chipsmod",
                        scalar_factor = #(G.jokers and G.jokers.cards or {}),
                        message_colour = G.C.BLUE
                    })
                end,
                chips = lenient_bignum(card.ability.extra.chips)
            }
        end
    end
}


-- tinkers construct
SMODS.Joker{ --Cobalt Joker
    key = "cobaltjoker",
    config = {
    },
    loc_txt = {
        ['name'] = 'Cobalt Joker',
        ['text'] = {
            [1] = '{C:attention}Retrigger{} the effect of',
            [2] = 'Joker to the right'
        },
        ['unlock'] = {
            [1] = 'Unlocked by default.'
        }
    },
    pos = {
        x = 1,
        y = 8
    },
    display_size = {
        w = 71 * 1, 
        h = 95 * 1
    },
    cost = 10,
    rarity = 3,
    blueprint_compat = true,
    eternal_compat = true,
    perishable_compat = true,
    unlocked = true,
    discovered = true,
    atlas = 'CustomJokers',

	calculate = function(self, card, context)

        if context.retrigger_joker then 
            return{
                repetitions = 1,
                retrigger_joker = retrigger_card
            }
        end
		if context.retrigger_joker_check and not context.retrigger_joker and context.other_card ~= self then
        local target_joker = nil
        local my_pos = nil
        for i = 1, #G.jokers.cards do
            if G.jokers.cards[i] == card then
                my_pos = i
                break
            end
        end
			if context.other_card == G.jokers.cards[my_pos + 1] and my_pos < #G.jokers.cards then
				return {
					message = localize("k_again_ex"),
					repetitions = 1,
					card = card,
				}
			else
				return nil, true
			end
		end
	end,
}

SMODS.Joker{ --Copper Joker
    key = "copperjoker",
    config = {
        extra = {
            multiplier = 0.25,
            base = 1
        }
    },
    loc_txt = {
        ['name'] = 'Copper Joker',
        ['text'] = {
            [1] = '{X:red,C:white}X#1#{} Mult for each',
            [2] = 'leftover hands',
            [3] = '{C:inactive}(Currently{} {X:red,C:white}X#2#{} {C:inactive}Mult){}'
        },
        ['unlock'] = {
            [1] = 'Unlocked by default.'
        }
    },
    pos = {
        x = 0,
        y = 8
    },
    display_size = {
        w = 71 * 1, 
        h = 95 * 1
    },
    cost = 6,
    rarity = 1,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = true,
    perishable_compat = true,
    unlocked = true,
    discovered = true,
    atlas = 'CustomJokers',
    
    loc_vars = function(self, info_queue, card)
        
        return {vars = {card.ability.extra.multiplier, card.ability.extra.base + ((G.GAME.current_round.hands_left or 0)) * card.ability.extra.multiplier}}
    end,
    
    calculate = function(self, card, context)
        if context.cardarea == G.jokers and context.joker_main or context.forcetrigger then
            return {
                Xmult = lenient_bignum(card.ability.extra.base + (G.GAME.current_round.hands_left) * card.ability.extra.multiplier)
            }
        end
    end
}


SMODS.Joker{ --Hepatizon Joker
    key = "hepatizonjoker",
    config = {
        extra = {
            rep = 0,
            current = 0
        }
    },
    loc_txt = {
        ['name'] = 'Hepatizon Joker',
        ['text'] = {
            [1] = 'Retrigger all played cards {C:attention}#1#{} time(s)',
            [2] = 'Gains {C:attention}+1{} repetition after playing {C:attention}3{}',
            [3] = 'consecutive hands that',
            [4] = 'contains a {C:attention}Straight{} {C:inactive}(#2#/3){}',
            [5] = '{C:inactive}Maximum of 10 retriggers{}'
        },
        ['unlock'] = {
            [1] = 'Unlocked by default.'
        }
    },
    pos = {
        x = 2,
        y = 8
    },
    display_size = {
        w = 71 * 1, 
        h = 95 * 1
    },
    cost = 8,
    rarity = 3,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = true,
    perishable_compat = false,
    unlocked = true,
    discovered = true,
    atlas = 'CustomJokers',
    
    loc_vars = function(self, info_queue, card)
        
        return {vars = {card.ability.extra.rep, card.ability.extra.current}}
    end,
    
    calculate = function(self, card, context)
        if context.before and context.cardarea == G.jokers  and not context.blueprint then
            if (next(context.poker_hands["Straight"]) and to_big(card.ability.extra.current) < to_big(2)) then
                return {
                    func = function()
                        card.ability.extra.current = (card.ability.extra.current) + 1
                        return true
                    end,
                    message = localize('k_upgrade_ex')
                }
            elseif (next(context.poker_hands["Straight"]) and to_big(card.ability.extra.current) >= to_big(2)) then
                return {
                    func = function()
                        card.ability.extra.current = 0
                        return true
                    end,
                    message = localize('k_upgrade_ex'),
                    extra = {
                        func = function()
                            card.ability.extra.rep = math.min(10, (card.ability.extra.rep) + 1)
                            return true
                        end,
                        colour = G.C.GREEN
                    }
                }
            elseif not (next(context.poker_hands["Straight"])) then
                return {
                    func = function()
                        card.ability.extra.current = 0
                        return true
                    end,
                    message = localize('k_reset')
                }
            end
        end
        if context.forcetrigger then
            return {
            func = function()
                card.ability.extra.rep = math.min(10, (card.ability.extra.rep) + 1)
                return true
            end,
            message = localize('k_upgrade_ex')
            }
        end
        if context.repetition and context.cardarea == G.play and to_big(card.ability.extra.rep) > to_big(0) then
            return {
                repetitions = math.min(10, (card.ability.extra.rep)),
                message = localize('k_again_ex')
            }
        end
    end
}

SMODS.Joker{ --Nahuatl Joker
    key = "nahuatljoker",
    config = {
        extra = {
            mod = 1,
            mult = 0
        }
    },
    loc_txt = {
        ['name'] = 'Nahuatl Joker',
        ['text'] = {
            [1] = 'if played hand is exactly {C:attention}3{} cards,',
            [2] = 'This Joker gains {C:mult}+#1#{} Mult and reduces',
            [3] = 'rank of each played card by {C:attention}1{}',
            [4] = 'every time it is triggered',
            [5] = '{C:inactive}(Currently{} {C:red}+#2#{} {C:inactive}Mult){}'
        },
        ['unlock'] = {
            [1] = 'Unlocked by default.'
        }
    },
    pos = {
        x = 9,
        y = 6
    },
    display_size = {
        w = 71 * 1, 
        h = 95 * 1
    },
    cost = 6,
    rarity = 2,
    blueprint_compat = false,
    demicoloncompat = true,
    eternal_compat = true,
    perishable_compat = false,
    unlocked = true,
    discovered = true,
    atlas = 'CustomJokers',

    loc_vars = function(self, info_queue, card)
        
        return {vars = {card.ability.extra.mod, card.ability.extra.mult}}
    end,
    
    calculate = function(self, card, context)
       if context.individual and context.cardarea == G.play and to_big(#context.full_hand) == to_big(3) then
            local scored_card = context.other_card
            G.E_MANAGER:add_event(Event({
                func = function()
                    assert(SMODS.modify_rank(scored_card, -1))
                    return true
                end
            }))
            return {
                func = function()
                    SMODS.scale_card(card, {
                        ref_table = card.ability.extra,
                        ref_value = "mult",
                        scalar_value = "mod",
                        message_colour = G.C.RED
                    })
                end
            }
        end
        if context.cardarea == G.jokers and context.joker_main then
            return {
                mult = lenient_bignum(card.ability.extra.mult)
            }
        end
        if context.forcetrigger then
            return {
                func = function()
                    SMODS.scale_card(card, {
                        ref_table = card.ability.extra,
                        ref_value = "mult",
                        scalar_value = "mod",
                        message_colour = G.C.RED
                    })
                end,
                mult = lenient_bignum(card.ability.extra.mult)
            }
        end
    end
}


SMODS.Joker{ --Rose Gold Joker
    key = "rosegoldjoker",
    config = {
        extra = {
			chips = 0.7,
			immutable = {
                slots = 2
			}
        }
    },
    loc_txt = {
        ['name'] = 'Rose Gold Joker',
        ['text'] = {
            [1] = '{C:attention}+#2#{} Joker slots',
            [2] = '{X:chips,C:white}X#1#{} Chips'
        },
        ['unlock'] = {
            [1] = 'Unlocked by default.'
        }
    },
    pos = {
        x = 8,
        y = 6
    },
    display_size = {
        w = 71 * 1, 
        h = 95 * 1
    },
    cost = 6,
    rarity = 2,
    blueprint_compat = false,
    eternal_compat = true,
    perishable_compat = false,
    unlocked = true,
    discovered = true,
    atlas = 'CustomJokers',

    loc_vars = function(self, info_queue, card)
        
        return {vars = {card.ability.extra.chips, card.ability.extra.immutable.slots}}
    end,
    
    calculate = function(self, card, context)
        if context.cardarea == G.jokers and context.joker_main and not context.blueprint then
            return {
                x_chips = lenient_bignum(card.ability.extra.chips)
            }
        end
    end,

    add_to_deck = function(self, card, from_debuff)
        G.jokers.config.card_limits.mod = G.jokers.config.card_limits.mod + card.ability.extra.immutable.slots
    end,

    remove_from_deck = function(self, card, from_debuff)
        G.jokers.config.card_limits.mod = G.jokers.config.card_limits.mod - card.ability.extra.immutable.slots
    end
}
local check_for_buy_space_ref = G.FUNCS.check_for_buy_space
G.FUNCS.check_for_buy_space = function(card)
    if card.config.center.key == "j_sholium_rosegoldjoker" then -- ignore slot limit when bought
        return true
    end
    return check_for_buy_space_ref(card)
end

local can_select_card_ref = G.FUNCS.can_select_card
G.FUNCS.can_select_card = function(e)
	if e.config.ref_table.config.center.key == "j_sholium_rosegoldjoker" then
		e.config.colour = G.C.GREEN
		e.config.button = "use_card"
	else
		can_select_card_ref(e)
	end
end
SMODS.Joker{ --Manyullyn Joker
    key = "manyullynjoker",
    config = {
        extra = {
            mult = 1,
            mod = 0.03
        }
    },
    loc_txt = {
        ['name'] = 'Manyullyn Joker',
        ['text'] = {
            [1] = 'When each played card is scored,',
            [2] = '{X:red,C:white}X#1#{} Mult and increase this by {X:red,C:white}#2#{}',
        },
        ['unlock'] = {
            [1] = 'Unlocked by default.'
        }
    },
    pos = {
        x = 3,
        y = 8
    },
    display_size = {
        w = 71 * 1, 
        h = 95 * 1
    },
    cost = 20,
    rarity = 4,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = true,
    perishable_compat = false,
    unlocked = true,
    discovered = true,
    atlas = 'CustomJokers',
    
    loc_vars = function(self, info_queue, card)
        
        return {vars = {card.ability.extra.mult, card.ability.extra.mod}}
    end,
    
    calculate = function(self, card, context)
        if context.individual and context.cardarea == G.play or context.forcetrigger then
            -- card.ability.extra.mult = lenient_bignum(card.ability.extra.mult + card.ability.extra.mod)
            return {
                func = function ()
                    SMODS.scale_card(card, {
                        ref_table = card.ability.extra,
                        ref_value = "mult",
                        scalar_value = "mod",
                        no_message = true
                    })
                end,
                Xmult = lenient_bignum(card.ability.extra.mult)
            }
        end
    end
}

-- 1.14 update

SMODS.Joker{ --toolsmith
    key = "toolsmith",
    config = {
        extra = {
            mult_mod = 1,
            mult = 0
        }
    },
    loc_txt = {
        ['name'] = 'Toolsmith',
        ['text'] = {
            [1] = 'This Joker gains {C:red}+#1#{} Mult',
            [2] = 'when a card is bought from shop',
            [3] = '{C:inactive}(Currently{} {C:red}+#2#{} {C:inactive}Mult){}'
        },
        ['unlock'] = {
            [1] = 'Unlocked by default.'
        }
    },
    pos = {
        x = 3,
        y = 12
    },
    display_size = {
        w = 71 * 1, 
        h = 95 * 1
    },
    cost = 4,
    rarity = 1,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = true,
    perishable_compat = false,
    unlocked = true,
    discovered = true,
    atlas = 'CustomJokers',
    
    loc_vars = function(self, info_queue, card)
        
        return {vars = {card.ability.extra.mult_mod, card.ability.extra.mult}}
    end,
    
    calculate = function(self, card, context)
        if context.buying_card  and not context.blueprint and not (context.card == card) then
            return {
                func = function ()
                    SMODS.scale_card(card, {
                        ref_table = card.ability.extra,
                        ref_value = "mult",
                        scalar_value = "mult_mod",
                        message_colour = G.C.RED
                    })
                end
            }
        end
        if context.cardarea == G.jokers and context.joker_main  then
            return {
                mult = lenient_bignum(card.ability.extra.mult)
            }
        end
        if context.forcetrigger then
            return {
                func = function ()
                    SMODS.scale_card(card, {
                        ref_table = card.ability.extra,
                        ref_value = "mult",
                        scalar_value = "mult_mod",
                        no_message = true
                    })
                end,
                mult = lenient_bignum(card.ability.extra.mult)
            }
        end
    end
}

SMODS.Joker{ --fletcher
    key = "fletcher",
    config = {
        extra = {
            req = 4,
            played = 0,
            money = 2,
            cardsinhand = 0
        }
    },
    loc_txt = {
        ['name'] = 'Fletcher',
        ['text'] = {
            [1] = 'Earns {C:gold}$#3#{}',
            [2] = 'every {C:attention}#1#{} card played {C:inactive}(#2#){}'
        },
        ['unlock'] = {
            [1] = 'Unlocked by default.'
        }
    },
    pos = {
        x = 7,
        y = 11
    },
    display_size = {
        w = 71 * 1, 
        h = 95 * 1
    },
    cost = 4,
    rarity = 1,
    blueprint_compat = true,
    eternal_compat = true,
    perishable_compat = true,
    unlocked = true,
    discovered = true,
    atlas = 'CustomJokers',
    
    loc_vars = function(self, info_queue, card)
        
        return {vars = {card.ability.extra.req, card.ability.extra.played, card.ability.extra.money, (#(G.hand and G.hand.cards or {}) or 0)}}
    end,
    
    calculate = function(self, card, context)
        if context.before and context.cardarea == G.jokers  and not context.blueprint then
            return {
                func = function()
                    card.ability.extra.played = (card.ability.extra.played) + #context.full_hand
                    return true
                end
            }
        end
        if context.cardarea == G.jokers and context.joker_main  then
            if to_big(card.ability.extra.played) >= to_big(card.ability.extra.req) then
                local dollar = math.floor(card.ability.extra.played / card.ability.extra.req)
                return {
                    func = function()
                        ease_dollars(dollar * card.ability.extra.money)
                        card.ability.extra.played = card.ability.extra.played - (dollar * card.ability.extra.req)
                    return true
                    end,
                    card_eval_status_text(context.blueprint_card or card, 'extra', nil, nil, nil, {message = "$"..tostring(dollar * card.ability.extra.money), colour = G.C.MONEY})
                }
            end
        end
    end
}

SMODS.Joker{ --mason
    key = "mason",
    config = {
        extra = {
            money = 3,
        }
    },
    loc_txt = {
        ['name'] = 'Mason',
        ['text'] = {
            [1] = 'Each played {C:attention}Stone Card{} gives',
            [2] = '{C:gold}$#1#{} when scored'
        },
        ['unlock'] = {
            [1] = 'Unlocked by default.'
        }
    },
    pos = {
        x = 7,
        y = 15
    },
    display_size = {
        w = 71 * 1, 
        h = 95 * 1
    },
    cost = 4,
    rarity = 1,
    blueprint_compat = true,
    eternal_compat = true,
    perishable_compat = true,
    enhancement_gate = 'm_stone',
    unlocked = true,
    discovered = true,
    atlas = 'CustomJokers',
    
    loc_vars = function(self, info_queue, card)
        
        return {vars = {card.ability.extra.money}}
    end,
    
    calculate = function(self, card, context)
        if context.individual and context.cardarea == G.play  then
            if SMODS.get_enhancements(context.other_card)["m_stone"] == true then
                return {
                    func = function()
                        ease_dollars(card.ability.extra.money)
                        return true
                    end,
                    message = "$"..tostring(card.ability.extra.money), colour = G.C.MONEY
                }
            end
        end
        if context.forcetrigger then
            return {
                func = function()
                    ease_dollars(card.ability.extra.money)
                    return true
                end,
                message = "$"..tostring(card.ability.extra.money), colour = G.C.MONEY
            }
        end
    end
}

SMODS.Joker{ --farmer
    key = "farmer",
    config = {
        extra = {
            discount_amount = '2'
        }
    },
    loc_txt = {
        ['name'] = 'Farmer',
        ['text'] = {
            [1] = 'Discount all consumables',
            [2] = 'and booster packs in shop by {C:money}$2{}'
        },
        ['unlock'] = {
            [1] = 'Unlocked by default.'
        }
    },
    pos = {
        x = 8,
        y = 11
    },
    display_size = {
        w = 71 * 1, 
        h = 95 * 1
    },
    cost = 4,
    rarity = 1,
    blueprint_compat = false,
    eternal_compat = true,
    perishable_compat = true,
    unlocked = true,
    discovered = true,
    atlas = 'CustomJokers',
    
    calculate = function(self, card, context)
    end,
    
    add_to_deck = function(self, card, from_debuff)
        G.E_MANAGER:add_event(Event({
            func = function()
                for k, v in pairs(G.I.CARD) do
                if v.set_cost then v:set_cost() end
                end
                return true
            end
        }))
    end,
    
    remove_from_deck = function(self, card, from_debuff)
        G.E_MANAGER:add_event(Event({
            func = function()
                for k, v in pairs(G.I.CARD) do
                if v.set_cost then v:set_cost() end
                end
                return true
            end
        }))
    end
} 
      
local card_set_cost_ref = Card.set_cost
function Card:set_cost()
    card_set_cost_ref(self)
    
    if next(SMODS.find_card("j_sholium_farmer")) then
        if (self.ability.set == 'Tarot' or self.ability.set == 'Planet' or self.ability.set == 'Spectral' or self.ability.set == 'Booster') then
            self.cost = math.max(0, self.cost - (2))
        end
    end
    
    self.sell_cost = math.max(1, math.floor(self.cost / 2)) + (self.ability.extra_value or 0)
    self.sell_cost_label = self.facing == 'back' and '?' or self.sell_cost
end


SMODS.Joker{ --cartographer
    key = "cartographer",
    config = {
        extra = {
        }
    },
    loc_txt = {
        ['name'] = 'Cartographer',
        ['text'] = {
            [1] = '{C:attention}+2{} Shop Slots'
        },
        ['unlock'] = {
            [1] = 'Unlocked by default.'
        }
    },
    pos = {
        x = 0,
        y = 12
    },
    display_size = {
        w = 71 * 1, 
        h = 95 * 1
    },
    cost = 4,
    rarity = 1,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = true,
    perishable_compat = true,
    unlocked = true,
    discovered = true,
    atlas = 'CustomJokers',
    
    calculate = function(self, card, context)
        if context.forcetrigger then
            change_shop_size(2)
        end
    end,
    
    add_to_deck = function(self, card, from_debuff)
        change_shop_size(2)
    end,
    
    remove_from_deck = function(self, card, from_debuff)
        change_shop_size(-2)
    end
}

SMODS.Joker{ --armorsmith
    key = "armorsmith",
    config = {
        extra = {
            bought = 0,
            xmult_mod = 0.25,
            xmult = 1,
            req = 4
        }
    },
    loc_txt = {
        ['name'] = 'Armorsmith',
        ['text'] = {
            [1] = 'This Joker gains {X:red,C:white}X#2#{} Mult',
            [2] = 'for every {C:attention}#4#{} cards {C:inactive}(#1#){} bought in shop',
            [3] = '{C:inactive}(Currently {}{X:red,C:white}X#3#{}{C:inactive} Mult){}'
        },
        ['unlock'] = {
            [1] = 'Unlocked by default.'
        }
    },
    pos = {
        x = 9,
        y = 11
    },
    display_size = {
        w = 71 * 1, 
        h = 95 * 1
    },
    cost = 7,
    rarity = 2,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = true,
    perishable_compat = false,
    unlocked = true,
    discovered = true,
    atlas = 'CustomJokers',
    
    loc_vars = function(self, info_queue, card)
        
        return {vars = {card.ability.extra.bought, card.ability.extra.xmult_mod, card.ability.extra.xmult, card.ability.extra.req}}
    end,
    
    calculate = function(self, card, context)
        if context.buying_card  and not context.blueprint and not (context.card == card) then
            return {
                func = function()
                    card.ability.extra.bought = (card.ability.extra.bought) + 1
                    if to_big(card.ability.extra.bought) >= to_big(card.ability.extra.req) then
                        card.ability.extra.bought = 0
                        SMODS.scale_card(card, {
                            ref_table = card.ability.extra,
                            ref_value = "xmult",
                            scalar_value = "xmult_mod",
                            message_colour = G.C.RED
                        })
                    end
                    return true
                end
            }
        end
        if context.cardarea == G.jokers and context.joker_main  then
            return {
                Xmult = lenient_bignum(card.ability.extra.xmult)
            }
        end
        if context.forcetrigger then
            return {
                func =  function ()
                    SMODS.scale_card(card, {
                        ref_table = card.ability.extra,
                        ref_value = "xmult",
                        scalar_value = "xmult_mod",
                        no_message = true
                    })
                end,
                Xmult = lenient_bignum(card.ability.extra.xmult)
            }
        end
    end
}
SMODS.Joker{ --librarian
    key = "librarian",
    config = {
        extra = {
            odds = 3
        }
    },
    loc_txt = {
        ['name'] = 'Librarian',
        ['text'] = {
            [1] = 'When shop is rerolled,',
            [2] = '{C:green}#1# in #2#{} chance to create',
            [3] = 'a random {C:spectral}Spectral{} card'
        },
        ['unlock'] = {
            [1] = 'Unlocked by default.'
        }
    },
    pos = {
        x = 2,
        y = 12
    },
    display_size = {
        w = 71 * 1, 
        h = 95 * 1
    },
    cost = 5,
    rarity = 2,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = true,
    perishable_compat = true,
    unlocked = true,
    discovered = true,
    atlas = 'CustomJokers',
    
    loc_vars = function(self, info_queue, card)
        
        local new_numerator, new_denominator = SMODS.get_probability_vars(card, 1, card.ability.extra.odds, 'j_sholium_librarian') 
        return {vars = {new_numerator, new_denominator}}
    end,
    
    calculate = function(self, card, context)
        if context.reroll_shop  then
            if true then
                if SMODS.pseudorandom_probability(card, 'group_0_7cec881a', 1, card.ability.extra.odds, 'j_sholium_librarian', false) then
                    SMODS.calculate_effect({func = function()
                        
                        for i = 1, math.min(1, G.consumeables.config.card_limit - #G.consumeables.cards) do
                            G.E_MANAGER:add_event(Event({
                                trigger = 'after',
                                delay = 0.4,
                                func = function()
                                    play_sound('timpani')
                                    SMODS.add_card({ set = 'Spectral', soulable = true, })                            
                                    card:juice_up(0.3, 0.5)
                                    return true
                                end
                            }))
                        end
                        delay(0.6)
                        
                        if created_consumable then
                            card_eval_status_text(context.blueprint_card or card, 'extra', nil, nil, nil, {message = localize('k_plus_spectral'), colour = G.C.SECONDARY_SET.Spectral})
                        end
                        return true
                    end}, card)
                end
            end
        end
        if context.forcetrigger then
                for i = 1, math.min(1, G.consumeables.config.card_limit - #G.consumeables.cards) do
                    G.E_MANAGER:add_event(Event({
                        trigger = 'after',
                        delay = 0.4,
                        func = function()
                            play_sound('timpani')
                            SMODS.add_card({ set = 'Spectral', soulable = true, })                            
                            card:juice_up(0.3, 0.5)
                            return true
                        end
                    }))
                end
                delay(0.6)
                        
                if created_consumable then
                    card_eval_status_text(context.blueprint_card or card, 'extra', nil, nil, nil, {message = localize('k_plus_spectral'), colour = G.C.SECONDARY_SET.Spectral})
                end
                return true
        end
    end
}
SMODS.Joker{ --cleric
    key = "cleric",
    config = {
        extra = {
            xmult = 1,
            xmult_mod = 0.32
        }
    },
    loc_txt = {
        ['name'] = 'Cleric',
        ['text'] = {
            [1] = 'This Joker gains {X:red,C:white}X#2#{} Mult',
            [2] = 'per scoring {C:attention}Mult Card{} played,',
            [3] = 'removes {C:attention}Mult Enhancement{} afterwards',
            [4] = '{C:inactive}(Currently{} {X:red,C:white}X#1#{} {C:inactive}Mult){}'
        },
        ['unlock'] = {
            [1] = 'Unlocked by default.'
        }
    },
    pos = {
        x = 1,
        y = 12
    },
    display_size = {
        w = 71 * 1, 
        h = 95 * 1
    },
    cost = 6,
    rarity = 2,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = true,
    perishable_compat = false,
    unlocked = true,
    discovered = true,
    atlas = 'CustomJokers',
    
    loc_vars = function(self, info_queue, card)
        
        return {vars = {card.ability.extra.xmult, card.ability.extra.xmult_mod}}
    end,
    
    calculate = function(self, card, context)
        if context.individual and context.cardarea == G.play  and not context.blueprint then
            if SMODS.get_enhancements(context.other_card)["m_mult"] == true then
                local scored_card = context.other_card
                G.E_MANAGER:add_event(Event({
                    func = function()
                        scored_card:set_ability(G.P_CENTERS.c_base)
                        return true
                    end
                }))
                return {
                    func = function ()
                        SMODS.scale_card(card, {
                            ref_table = card.ability.extra,
                            ref_value = "xmult",
                            scalar_value = "xmult_mod",
                            message_colour = G.C.RED
                        })
                    end
                }
            end
        end
        if context.cardarea == G.jokers and context.joker_main then
            return {
                Xmult = lenient_bignum(card.ability.extra.xmult)
            }
        end
        if context.forcetrigger then
            return {
                func = function ()
                    SMODS.scale_card(card, {
                        ref_table = card.ability.extra,
                        ref_value = "xmult",
                        scalar_value = "xmult_mod",
                        no_message = true
                    })
                end,
                Xmult = lenient_bignum(card.ability.extra.xmult)
            }
        end
    end
}


SMODS.Joker{ --nitwit
    key = "nitwit",
    config = {
        extra = {
        }
    },
    loc_txt = {
        ['name'] = 'Nitwit',
        ['text'] = {
            [1] = 'insert text here'
        },
        ['unlock'] = {
            [1] = 'Unlocked by default.'
        }
    },
    pos = {
        x = 4,
        y = 12
    },
    display_size = {
        w = 71 * 1, 
        h = 95 * 1
    },
    cost = 10,
    rarity = 3,
    blueprint_compat = false,
    eternal_compat = false,
    perishable_compat = false,
    unlocked = true,
    discovered = true,
    atlas = 'CustomJokers',
    
    calculate = function(self, card, context)
        if context.cardarea == G.jokers and context.joker_main  and not context.blueprint then
            local created_joker = false
            if #G.jokers.cards + G.GAME.joker_buffer < G.jokers.config.card_limit then
                created_joker = true
                G.GAME.joker_buffer = G.GAME.joker_buffer + 1
                G.E_MANAGER:add_event(Event({
                    func = function()
                        local joker_card = SMODS.add_card({ set = 'Joker', key = 'j_sholium_nitwit' })
                        if joker_card then
                            
                            
                        end
                        G.GAME.joker_buffer = 0
                        return true
                    end
                }))
            end
            return {
                message = created_joker and localize('k_plus_joker') or nil
            }
        end
    end
}

SMODS.Joker{ --wandering trader
    key = "wanderingtrader",
    config = {
        extra = {
            remaining = 10
        }
    },
    loc_txt = {
        ['name'] = 'Wandering Trader',
        ['text'] = {
            [1] = 'Create a random consumable',
            [2] = 'for the next {C:attention}#1#{} cards',
            [3] = 'purchased from shop'
        },
        ['unlock'] = {
            [1] = 'Unlocked by default.'
        }
    },
    pos = {
        x = 8,
        y = 15
    },
    display_size = {
        w = 71 * 1, 
        h = 95 * 1
    },
    cost = 3,
    rarity = 2,
    blueprint_compat = false,
    demicoloncompat = true,
    eternal_compat = false,
    perishable_compat = true,
    unlocked = true,
    discovered = true,
    atlas = 'CustomJokers',

    loc_vars = function(self, info_queue, card)
        return {vars = {card.ability.extra.remaining}}
    end,
    
    set_ability = function(self, card, initial)
        card:add_sticker('perishable', true)
    end,

    calculate = function(self, card, context)
        if context.buying_card and context.card ~= card and to_big(card.ability.extra.remaining) > to_big(0) or context.forcetrigger then
            return {
                func = function()
                    for i = 1, math.min(1, G.consumeables.config.card_limit - #G.consumeables.cards) do
                        G.E_MANAGER:add_event(Event({
                            trigger = 'after',
                            delay = 0.4,
                            func = function()
                                play_sound('timpani')
                                local sets = {'Tarot', 'Planet', 'Spectral'}
                                local random_set = pseudorandom_element(sets, 'random_consumable_set')
                                SMODS.add_card({ set = random_set, soulable = true, })                            
                                card:juice_up(0.3, 0.5)
                                return true
                            end
                        }))
                    end
                    delay(0.6)
                    
                    if created_consumable then
                        card_eval_status_text(context.blueprint_card or card, 'extra', nil, nil, nil, {message = localize('k_plus_consumable'), colour = G.C.PURPLE})
                    end
                    return true
                end,
                extra = {
                    func = function()
                        card.ability.extra.remaining = lenient_bignum(card.ability.extra.remaining) - 1
                        return true
                    end
                }
            }
        end
    end
}
-- illagers

SMODS.Joker{ --pillager
    key = "pillager",
    config = {
        extra = {
            retrigger = 2
        }
    },
    loc_txt = {
        ['name'] = 'Pillager',
        ['text'] = {
            [1] = 'Retrigger {C:attention}first{} held in hand',
            [2] = 'card {C:attention}#1#{} times' -- "borrowed" from bloonlatro
        },
        ['unlock'] = {
            [1] = 'Unlocked by default.'
        }
    },
    pos = {
        x = 0,
        y = 16
    },
    display_size = {
        w = 71 * 1, 
        h = 95 * 1
    },
    cost = 5,
    rarity = 1,
    blueprint_compat = true,
    eternal_compat = true,
    perishable_compat = true,
    unlocked = true,
    discovered = true,
    atlas = 'CustomJokers',

    loc_vars = function(self, info_queue, card)
        return { vars = { card.ability.extra.retrigger } }
    end,
    
    calculate = function(self, card, context)
        if context.repetition and context.cardarea == G.hand and context.other_card == G.hand.cards[1] and (next(context.card_effects[1]) or #context.card_effects > 1) then
            return {
                message = localize('k_again_ex'),
                repetitions = lenient_bignum(card.ability.extra.retrigger)
            }
        end
    end
}

SMODS.Joker{ --vindicator
    key = "vindicator",
    config = {
        extra = {
            xmult = 1,
            multiplier = 0.13 -- yes it's 0.2 in cryptid but 0.2 is extremely op
        }
    },
    loc_txt = {
        ['name'] = 'Vindicator',
        ['text'] = {
            [1] = 'When {C:attention}Blind{} is selected, destroy',
            [2] = '{C:attention}Joker{} to the left, and add',
            [3] = '{X:red,C:white}#2#x{} its sell value to {X:red,C:white}XMult{}',
            [4] = '{C:inactive}(Currently{} {X:red,C:white}X#1#{} {C:inactive}Mult){}'
        },
        ['unlock'] = {
            [1] = 'Unlocked by default.'
        }
    },
    pos = {
        x = 1,
        y = 16
    },
    display_size = {
        w = 71 * 1, 
        h = 95 * 1
    },
    cost = 6,
    rarity = 2,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = true,
    perishable_compat = false,
    unlocked = true,
    discovered = true,
    atlas = 'CustomJokers',
    
    loc_vars = function(self, info_queue, card)
        
        return {vars = {card.ability.extra.xmult, card.ability.extra.multiplier}}
    end,
    
    calculate = function(self, card, context)
        if context.cardarea == G.jokers and context.joker_main then
            return {
                Xmult = lenient_bignum(card.ability.extra.xmult)
            }
        end
        if context.setting_blind and not context.blueprint then
            return {
                func = function()
                    local my_pos = nil
                    for i = 1, #G.jokers.cards do
                        if G.jokers.cards[i] == card then
                            my_pos = i
                            break
                        end
                    end
                    local target_joker = nil
                    if my_pos and my_pos > 1 then
                        local joker = G.jokers.cards[my_pos - 1]
                        if not SMODS.is_eternal(joker) and not joker.getting_sliced then
                            target_joker = joker
                        end
                    end
                    
                    if target_joker then
                        local joker_sell_value = target_joker.sell_cost or 0
                        SMODS.scale_card(card, {
                            ref_table = card.ability.extra,
                            ref_value = "xmult",
                            scalar_value = "multiplier",
                            scalar_factor = joker_sell_value,
                            no_message = true
                        })
                        target_joker.getting_sliced = true
                        G.E_MANAGER:add_event(Event({
                            func = function()
                                target_joker:start_dissolve({G.C.RED}, nil, 1.6)
                                return true
                            end
                        }))
                        card_eval_status_text(context.blueprint_card or card, 'extra', nil, nil, nil, {message = "Destroyed!", colour = G.C.RED})
                    end
                    return true
                end
            }
        end
        if context.forcetrigger then
            return {
                func = function()
                    local my_pos = nil
                    for i = 1, #G.jokers.cards do
                        if G.jokers.cards[i] == card then
                            my_pos = i
                            break
                        end
                    end
                    local target_joker = nil
                    if my_pos and my_pos > 1 then
                        local joker = G.jokers.cards[my_pos - 1]
                        if not SMODS.is_eternal(joker) and not joker.getting_sliced then
                            target_joker = joker
                        end
                    end
                    
                    if target_joker then
                        local joker_sell_value = target_joker.sell_cost or 0
                        SMODS.scale_card(card, {
                            ref_table = card.ability.extra,
                            ref_value = "xmult",
                            scalar_value = "multiplier",
                            scalar_factor = joker_sell_value,
                            no_message = true
                        })
                        target_joker.getting_sliced = true
                        G.E_MANAGER:add_event(Event({
                            func = function()
                                target_joker:start_dissolve({G.C.RED}, nil, 1.6)
                                return true
                            end
                        }))
                        card_eval_status_text(context.blueprint_card or card, 'extra', nil, nil, nil, {message = "Destroyed!", colour = G.C.RED})
                    end
                    return true
                end,
                Xmult = lenient_bignum(card.ability.extra.xmult)
            }
        end
    end
}

SMODS.Joker{ --evoker
    key = "evoker",
    config = {
        extra = {
            mult = 10
        }
    },
    loc_txt = {
        ['name'] = 'Evoker',
        ['text'] = {
            [1] = 'Create 3 {C:attention}Random{}{C:planet} Planets{}',
            [2] = 'on the first hand of the round',
            [3] = 'All held in hand {C:clubs}dark-suited{}',
            [4] = 'cards give {C:red}+#1#{} Mult',
            [5] = 'on the last hand of the round'
        },
        ['unlock'] = {
            [1] = 'Unlocked by default.'
        }
    },
    pos = {
        x = 2,
        y = 16
    },
    display_size = {
        w = 71 * 1, 
        h = 95 * 1
    },
    cost = 7,
    rarity = 2,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = true,
    perishable_compat = true,
    unlocked = true,
    discovered = true,
    atlas = 'CustomJokers',

    loc_vars = function(self, info_queue, card)
        return {vars = {card.ability.extra.mult}}
    end,
    
    calculate = function(self, card, context)
        if context.joker_main then
            if to_big(G.GAME.current_round.hands_played) == to_big(0) then
                return {
                    func = function()
                        for i = 1, math.min(3, G.consumeables.config.card_limit - #G.consumeables.cards) do
                            G.E_MANAGER:add_event(Event({
                                trigger = 'after',
                                delay = 0.4,
                                func = function()
                                    play_sound('timpani')
                                    SMODS.add_card({ set = 'Planet'})                            
                                    card:juice_up(0.3, 0.5)
                                    return true
                                end
                            }))
                        end
                        delay(0.6)
                        
                        if created_consumable then
                            card_eval_status_text(context.blueprint_card or card, 'extra', nil, nil, nil, {message = localize('k_plus_planet'), colour = G.C.SECONDARY_SET.Planet})
                        end
                        return true
                    end
                }
            end
        end
        if context.individual and context.cardarea == G.hand and not context.end_of_round then
            if (context.other_card:is_suit("Clubs") or context.other_card:is_suit("Spades")) and to_big(G.GAME.current_round.hands_left) == to_big(0) then
                return {
                    mult = lenient_bignum(card.ability.extra.mult)
                }
            end
        end
        if context.forcetrigger then
            return {
                mult = lenient_bignum(card.ability.extra.mult)
            }
        end
    end
}

SMODS.Joker{ --ravager
    key = "ravager",
    config = {
        extra = {
            xmult = 3
        }
    },
    loc_txt = {
        ['name'] = 'Ravager',
        ['text'] = {
            [1] = '{X:red,C:white}X#1#{} Mult',
            [2] = 'before hand starts scoring'
        },
        ['unlock'] = {
            [1] = 'Unlocked by default.'
        }
    },
    pos = {
        x = 3,
        y = 16
    },
    display_size = {
        w = 71 * 1, 
        h = 95 * 1
    },
    cost = 7,
    rarity = 2,
    blueprint_compat = true,
    eternal_compat = true,
    perishable_compat = true,
    unlocked = true,
    discovered = true,
    atlas = 'CustomJokers',

    loc_vars = function(self, info_queue, card)
        
        return {vars = {card.ability.extra.xmult}}
    end,

    calculate = function(self, card, context)
        if context.initial_scoring_step or context.forcetrigger then
            return {
                Xmult = lenient_bignum(card.ability.extra.xmult)
            }
        end
    end
}

-- hostile mobs

SMODS.Joker{ --zombie
    key = "zombie",
    config = {
        extra = {
        }
    },
    loc_txt = {
        ['name'] = 'Zombie',
        ['text'] = {
            [1] = 'When this card is sold,',
            [2] = 'create 2 {C:attention}Empress{}{C:tarot} Tarots{}'
        },
        ['unlock'] = {
            [1] = 'Unlocked by default.'
        }
    },
    pos = {
        x = 3,
        y = 10
    },
    display_size = {
        w = 71 * 1, 
        h = 95 * 1
    },
    cost = 4,
    rarity = 1,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = false,
    perishable_compat = true,
    unlocked = true,
    discovered = true,
    atlas = 'CustomJokers',
    
    calculate = function(self, card, context)
        if context.selling_self or context.forcetrigger then
            return {
                func = function()
                    
                    for i = 1, math.min(2, G.consumeables.config.card_limit - #G.consumeables.cards) do
                        G.E_MANAGER:add_event(Event({
                            trigger = 'after',
                            delay = 0.4,
                            func = function()
                                play_sound('timpani')
                                SMODS.add_card({ set = 'Tarot', key = 'c_empress'})                            
                                card:juice_up(0.3, 0.5)
                                return true
                            end
                        }))
                    end
                    delay(0.6)
                    
                    if created_consumable then
                        card_eval_status_text(context.blueprint_card or card, 'extra', nil, nil, nil, {message = localize('k_plus_tarot'), colour = G.C.PURPLE})
                    end
                    return true
                end
            }
        end
    end
}

SMODS.Joker{ --creeper
    key = "creeper",
    config = {
        extra = {
            xmult = 3
        }
    },
    loc_txt = {
        ['name'] = 'Creeper',
        ['text'] = {
            [1] = 'On last hand of the round,',
            [2] = '{X:red,C:white}X#1#{} Mult and destory all scoring cards',
            [3] = 'and {C:red}self destucts{}'
        },
        ['unlock'] = {
            [1] = 'Unlocked by default.'
        }
    },
    pos = {
        x = 4,
        y = 10
    },
    display_size = {
        w = 71 * 1, 
        h = 95 * 1
    },
    cost = 5,
    rarity = 1,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = false,
    perishable_compat = true,
    unlocked = true,
    discovered = true,
    atlas = 'CustomJokers',
    
    loc_vars = function(self, info_queue, card)
        
        return {vars = {card.ability.extra.xmult}}
    end,
    
    calculate = function(self, card, context)
        if (context.cardarea == G.jokers and context.joker_main and to_big(G.GAME.current_round.hands_left) <= to_big(0)) or context.forcetrigger then
            return {
                Xmult = lenient_bignum(card.ability.extra.xmult)
            }
        end
        if context.after and context.cardarea == G.jokers  and not context.blueprint then
            if to_big(G.GAME.current_round.hands_left) <= to_big(0) then
                return {
                    func = function()
                        local target_joker = card
                        
                        if target_joker then
                            target_joker.getting_sliced = true
                            G.E_MANAGER:add_event(Event({
                                func = function()
                                    target_joker:explode({G.C.RED}, nil, 1.6)
                                    return true
                                end
                            }))
                        end
                        return true
                    end
                }
            end
        end
        if context.destroy_card and context.destroy_card.should_destroy  then
            return { remove = true }
        end
        if context.individual and context.cardarea == G.play  then
            context.other_card.should_destroy = false
            if to_big(G.GAME.current_round.hands_left) <= to_big(0) then
                context.other_card.should_destroy = true
            end
        end
    end
}
SMODS.Joker{ --skeleton
    key = "skeleton",
    config = {
        extra = {
            mult = 10,
            scored = 0
        }
    },
    loc_txt = {
        ['name'] = 'Skeleton',
        ['text'] = {
            [1] = '{C:red}+#1#{} Mult every 3 cards scored',
            [2] = '{C:inactive}(#2#/3){}'
        },
        ['unlock'] = {
            [1] = 'Unlocked by default.'
        }
    },
    pos = {
        x = 6,
        y = 10
    },
    display_size = {
        w = 71 * 1, 
        h = 95 * 1
    },
    cost = 4,
    rarity = 1,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = true,
    perishable_compat = true,
    unlocked = true,
    discovered = true,
    atlas = 'CustomJokers',
    
    loc_vars = function(self, info_queue, card)
        
        return {vars = {card.ability.extra.mult, card.ability.extra.scored}}
    end,
    
    calculate = function(self, card, context)
        if context.individual and context.cardarea == G.play  then
            if to_big((card.ability.extra.scored or 0)) < to_big(2) then
                card.ability.extra.scored = (card.ability.extra.scored) + 1
            else
                card.ability.extra.scored = 0
                return {
                    mult = lenient_bignum(card.ability.extra.mult)
                }
            end
        end
        if context.forcetrigger then
            return {
                mult = lenient_bignum(card.ability.extra.mult)
            }
        end
    end
}
SMODS.Joker{ --babyzombie
    key = "babyzombie",
    config = {
        extra = {
            odds = 2,
        }
    },
    loc_txt = {
        ['name'] = 'Baby Zombie',
        ['text'] = {
            [1] = 'Each scoring card has',
            [2] = '{C:green}#1# in #2#{} chance to retrigger'
        },
        ['unlock'] = {
            [1] = 'Unlocked by default.'
        }
    },
    pos = {
        x = 5,
        y = 10
    },
    display_size = {
        w = 71 * 0.6, 
        h = 95 * 0.6
    },
    cost = 5,
    rarity = 1,
    blueprint_compat = true,
    eternal_compat = true,
    perishable_compat = true,
    unlocked = true,
    discovered = true,
    atlas = 'CustomJokers',
    
    loc_vars = function(self, info_queue, card)
        
        local new_numerator, new_denominator = SMODS.get_probability_vars(card, 1, card.ability.extra.odds, 'j_sholium_babyzombie') 
        return {vars = {new_numerator, new_denominator}}
    end,
    
    calculate = function(self, card, context)
        if context.repetition and context.cardarea == G.play then
            if SMODS.pseudorandom_probability(card, 'group_0_51a47a35', 1, card.ability.extra.odds, 'j_sholium_babyzombie', false) then
                return {
                    repetitions = 1,
                    message = localize('k_again_ex')
                }
            end
        end
    end
}
SMODS.Joker{ --spider
    key = "spider",
    config = {
        extra = {
            pb_bonus = 16,
            perma_bouns = 0
        }
    },
    loc_txt = {
        ['name'] = 'Spider',
        ['text'] = {
            [1] = 'Each played {C:attention}8{} permanently',
            [2] = 'gains {C:blue}+#1#{} Chips when scored'
        },
        ['unlock'] = {
            [1] = 'Unlocked by default.'
        }
    },
    pos = {
        x = 9,
        y = 10
    },
    display_size = {
        w = 71 * 1, 
        h = 95 * 1
    },
    cost = 4,
    rarity = 1,
    blueprint_compat = true,
    eternal_compat = true,
    perishable_compat = true,
    unlocked = true,
    discovered = true,
    atlas = 'CustomJokers',
    
    loc_vars = function(self, info_queue, card)
        
        return {vars = {card.ability.extra.pb_bonus}}
    end,
    
    calculate = function(self, card, context)
        if context.individual and context.cardarea == G.play  then
            if context.other_card:get_id() == 8 then
                context.other_card.ability.perma_bonus = lenient_bignum(context.other_card.ability.perma_bonus) or 0
                context.other_card.ability.perma_bonus = lenient_bignum(context.other_card.ability.perma_bonus) + lenient_bignum(card.ability.extra.pb_bonus)
                return {
                    extra = { message = localize('k_upgrade_ex'), colour = G.C.CHIPS }, card = card
                }
            end
        end
    end
}
SMODS.Joker{ --witch
    key = "witch",
    config = {
        extra = {
            played = 0,
            req = 2
        }
    },
    loc_txt = {
        ['name'] = 'Witch',
        ['text'] = {
            [1] = 'Create a random {C:tarot}Tarot{}',
            [2] = 'for every {C:attention}#2#{} hands played {C:inactive}(#1#){}',
        },
        ['unlock'] = {
            [1] = 'Unlocked by default.'
        }
    },
    pos = {
        x = 7,
        y = 10
    },
    display_size = {
        w = 71 * 1, 
        h = 95 * 1
    },
    cost = 6,
    rarity = 2,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = true,
    perishable_compat = true,
    unlocked = true,
    discovered = true,
    atlas = 'CustomJokers',
    
    loc_vars = function(self, info_queue, card)
        
        return {vars = {card.ability.extra.played, card.ability.extra.req}}
    end,
    
    calculate = function(self, card, context)
        if context.cardarea == G.jokers and context.joker_main or context.forcetrigger then
            return {
                func = function ()
                    if not context.blueprint then
                        card.ability.extra.played = (card.ability.extra.played) + 1
                    end
                    if to_big(card.ability.extra.played) >= to_big(card.ability.extra.req) then
                        for i = 1, math.min(1, G.consumeables.config.card_limit - #G.consumeables.cards) do
                            G.E_MANAGER:add_event(Event({
                                trigger = 'after',
                                delay = 0.4,
                                func = function()
                                    play_sound('timpani')
                                    SMODS.add_card({ set = 'Tarot', })                            
                                    card:juice_up(0.3, 0.5)
                                    return true
                                end
                            }))
                        end
                        card_eval_status_text(context.blueprint_card or card, 'extra', nil, nil, nil, {message = localize('k_plus_tarot'), colour = G.C.PURPLE})
                        delay(0.6)
                    end
                end
            }
        end
        if context.after and context.cardarea == G.jokers  and not context.blueprint then
            if to_big(card.ability.extra.played) >= to_big(card.ability.extra.req) then
                return {
                    func = function()
                        card.ability.extra.played = 0
                        return true
                    end
                }
            end
        end
    end
}

SMODS.Joker{ --enderman
    key = "enderman",
    config = {
        extra = {
            xmult = 1
        }
    },
    loc_txt = {
        ['name'] = 'Enderman',
        ['text'] = {
            [1] = 'Convert each remaining discards',
            [2] = 'into {X:red,C:white}X1{} Mult on first hand of the round,',
            [3] = '{C:attention}Resets{} at end of round',
            [4] = '{C:inactive}(Currently {}{X:red,C:white}X#1#{}{C:inactive} Mult){}'
        },
        ['unlock'] = {
            [1] = 'Unlocked by default.'
        }
    },
    pos = {
        x = 8,
        y = 10
    },
    display_size = {
        w = 71 * 1, 
        h = 95 * 1
    },
    cost = 6,
    rarity = 2,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = true,
    perishable_compat = false,
    unlocked = true,
    discovered = true,
    atlas = 'CustomJokers',
    
    loc_vars = function(self, info_queue, card)
        
        return {vars = {card.ability.extra.xmult}}
    end,
    
    calculate = function(self, card, context)
        if context.before and context.cardarea == G.jokers  and not context.blueprint then
            if G.GAME.current_round.hands_played == 0 then
                return {
                    func = function()
                        card.ability.extra.xmult = 1 + (G.GAME.current_round.discards_left or 0)
                        return true
                    end,
                    extra = {
                        
                        func = function()
                            card_eval_status_text(context.blueprint_card or card, 'extra', nil, nil, nil, {message = tostring(card.ability.extra.xmult), colour = G.C.BLUE})
                            G.GAME.current_round.discards_left = 0
                            return true
                        end,
                        colour = G.C.GREEN
                    }
                }
            end
        end
        if context.end_of_round and context.game_over == false and context.main_eval  and not context.blueprint then
            return {
                func = function()
                    card.ability.extra.xmult = 1
                    return true
                end
            }
        end
        if context.cardarea == G.jokers and context.joker_main or context.forcetrigger then
            return {
                Xmult = lenient_bignum(card.ability.extra.xmult)
            }
        end
    end
}

SMODS.Joker{ --guardian
    key = "guardian",
    config = {
        extra = {
            mult = 11
        }
    },
    loc_txt = {
        ['name'] = 'Guardian',
        ['text'] = {
            [1] = 'Each played {C:attention}3, 6, 9{}',
            [2] = 'gives {C:red}+#1#{} Mult when scored'
        },
        ['unlock'] = {
            [1] = ''
        }
    },
    pos = {
        x = 0,
        y = 11
    },
    display_size = {
        w = 71 * 1, 
        h = 95 * 1
    },
    cost = 6,
    rarity = 2,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = true,
    perishable_compat = true,
    unlocked = true,
    discovered = true,
    atlas = 'CustomJokers',

    loc_vars = function(self, info_queue, card)
        
        return {vars = {card.ability.extra.mult}}
    end,

    calculate = function(self, card, context)
        if context.individual and context.cardarea == G.play then
            if (context.other_card:get_id() == 3 or context.other_card:get_id() == 6 or context.other_card:get_id() == 9) then
                return {
                    mult = lenient_bignum(card.ability.extra.mult)
                }
            end
        end
        if context.forcetrigger then
            return {
                mult = lenient_bignum(card.ability.extra.mult)
            }
        end
    end
}
SMODS.Joker{ --elderguardian
    key = "elderguardian",
    config = {
        extra = {
            money = 8
        }
    },
    loc_txt = {
        ['name'] = 'Elder Guardian',
        ['text'] = {
            [1] = 'Each played {C:attention}3, 6, 9{}',
            [2] = 'gives {C:money}+$#1#{} when scored'
        },
        ['unlock'] = {
            [1] = 'Unlocked by default.'
        }
    },
    pos = {
        x = 1,
        y = 11
    },
    display_size = {
        w = 71 * 1, 
        h = 95 * 1
    },
    cost = 8,
    rarity = 3,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = true,
    perishable_compat = true,
    unlocked = true,
    discovered = true,
    atlas = 'CustomJokers',
    
    loc_vars = function(self, info_queue, card)
        
        return {vars = {card.ability.extra.money}}
    end,
    
    calculate = function(self, card, context)
        if context.individual and context.cardarea == G.play  then
            if (context.other_card:get_id() == 3) or (context.other_card:get_id() == 6) or (context.other_card:get_id() == 9) then
                return {
                    
                    func = function()
                        
                        local current_dollars = G.GAME.dollars
                        local target_dollars = G.GAME.dollars + card.ability.extra.money
                        local dollar_value = target_dollars - current_dollars
                        ease_dollars(dollar_value)
                        card_eval_status_text(context.other_card or card, 'extra', nil, nil, nil, {message = "$"..tostring(card.ability.extra.money), colour = G.C.MONEY})
                        return true
                    end
                }
            end
        end
        if context.forcetrigger then
            return {
                dollars = lenient_bignum(card.ability.extra.money)
            }
        end
    end
}
SMODS.Joker{ --breeze
    key = "breeze",
    config = {
        extra = {
            tags = "tag_double" -- code "borrowed" from Fusion Force
        }
    },
    loc_txt = {
        ['name'] = 'Breeze',
        ['text'] = {
            [1] = 'When a {C:attention}Blind{} is skipped,',
            [2] = 'create a copy of gained {C:attention}Tag{}'
        },
        ['unlock'] = {
            [1] = ''
        }
    },
    pos = {
        x = 9,
        y = 15
    },
    display_size = {
        w = 71 * 1, 
        h = 95 * 1
    },
    cost = 6,
    rarity = 2,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = true,
    perishable_compat = true,
    unlocked = true,
    discovered = true,
    atlas = 'CustomJokers',

    loc_vars = function(self, info_queue, card)
        
    end,

    calculate = function(self, card, context)
        if context.tag_added and not context.blueprint and not context.retrigger_joker then
            card.ability.extra.tag = context.tag_added.key
        end
        if context.skip_blind or context.forcetrigger then
            G.E_MANAGER:add_event(Event({
                func = (function() 
                    add_tag(Tag(card.ability.extra.tag))
                    return true
                end)
            }))
            return nil, true
        end
    end
}
SMODS.Joker{ --Piglin
    key = "piglin",
    config = {
        extra = {
            tarot = 0
        }
    },
    loc_txt = {
        ['name'] = 'Piglin',
        ['text'] = {
            [1] = 'Grant a {C:dark_edition}Negative{} {C:tarot}Tarot{} if played hand',
            [2] = 'contains a scoring {C:attention}Gold Card{}'
        },
        ['unlock'] = {
            [1] = 'Unlocked by default.'
        }
    },
    pos = {
        x = 0,
        y = 7
    },
    display_size = {
        w = 71 * 1, 
        h = 95 * 1
    },
    cost = 3,
    rarity = 1,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = true,
    perishable_compat = true,
    enhancement_gate = 'm_gold',
    unlocked = true,
    discovered = true,
    atlas = 'CustomJokers',
    
    loc_vars = function(self, info_queue, card)
        
        return {vars = {card.ability.extra.tarot}}
    end,
    
    calculate = function(self, card, context)
        if context.individual and context.cardarea == G.play  and not context.blueprint then
            if (SMODS.get_enhancements(context.other_card)["m_gold"] == true and to_big((card.ability.extra.tarot or 0)) < to_big(1)) then
                card.ability.extra.tarot = 1
            end
        end
        if context.cardarea == G.jokers and context.joker_main  then
            if to_big(card.ability.extra.tarot) > to_big(0) then
                for i = 1, 1 do
                    G.E_MANAGER:add_event(Event({
                        trigger = 'after',
                        delay = 0.4,
                        func = function()
                            play_sound('timpani')
                            SMODS.add_card({ set = 'Tarot', edition = 'e_negative'})                            
                            card:juice_up(0.3, 0.5)
                            return true
                        end
                    }))
                end
                delay(0.6)
                return {
                    message = created_consumable and localize('k_plus_tarot') or nil
                }
            end
        end
        if context.after and context.cardarea == G.jokers  and not context.blueprint then
            return {
                func = function()
                    card.ability.extra.tarot = 0
                    return true
                end
            }
        end
        if context.forcetrigger then
            for i = 1, 1 do
                G.E_MANAGER:add_event(Event({
                    trigger = 'after',
                    delay = 0.4,
                    func = function()
                        play_sound('timpani')
                        SMODS.add_card({ set = 'Tarot', edition = 'e_negative'})                            
                        card:juice_up(0.3, 0.5)
                        return true
                    end
                }))
            end
        end
    end
}
SMODS.Joker{ --zombiepigman
    key = "zombiepigman",
    config = {
        extra = {
        }
    },
    loc_txt = {
        ['name'] = 'Zombified Piglin',
        ['text'] = {
            [1] = 'When this card is sold,',
            [2] = 'create a {C:attention}Devil{} and an {C:attention}Empress{}'
        },
        ['unlock'] = {
            [1] = 'Unlocked by default.'
        }
    },
    pos = {
        x = 2,
        y = 11
    },
    display_size = {
        w = 71 * 1, 
        h = 95 * 1
    },
    cost = 6,
    rarity = 1,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = false,
    perishable_compat = true,
    unlocked = true,
    discovered = true,
    atlas = 'CustomJokers',
    
    calculate = function(self, card, context)
        if context.selling_self  and not context.blueprint or context.forcetrigger then
            return {
                func = function()
                    
                    for i = 1, math.min(1, G.consumeables.config.card_limit - #G.consumeables.cards) do
                        G.E_MANAGER:add_event(Event({
                            trigger = 'after',
                            delay = 0.4,
                            func = function()
                                play_sound('timpani')
                                SMODS.add_card({ set = 'Tarot', key = 'c_devil'})                            
                                card:juice_up(0.3, 0.5)
                                return true
                            end
                        }))
                    end
                    delay(0.6)
                    return true
                end,
                extra = {
                    func = function()
                        
                        for i = 1, math.min(1, G.consumeables.config.card_limit - #G.consumeables.cards) do
                            G.E_MANAGER:add_event(Event({
                                trigger = 'after',
                                delay = 0.4,
                                func = function()
                                    play_sound('timpani')
                                    SMODS.add_card({ set = 'Tarot', key = 'c_empress'})                            
                                    card:juice_up(0.3, 0.5)
                                    return true
                                end
                            }))
                        end
                        delay(0.6)
                        return true
                    end,
                    colour = G.C.PURPLE
                }
            }
        end
    end
}
SMODS.Joker{ --hoglin
    key = "hoglin",
    config = {
        extra = {
            mult = 8
        }
    },
    loc_txt = {
        ['name'] = 'Hoglin',
        ['text'] = {
            [1] = '{C:red}+#1#{} Mult before',
            [2] = 'hand starts scoring'
        },
        ['unlock'] = {
            [1] = 'Unlocked by default.'
        }
    },
    pos = {
        x = 3,
        y = 11
    },
    display_size = {
        w = 71 * 1, 
        h = 95 * 1
    },
    cost = 3,
    rarity = 1,
    blueprint_compat = true,
    eternal_compat = true,
    perishable_compat = true,
    unlocked = true,
    discovered = true,
    atlas = 'CustomJokers',

    loc_vars = function(self, info_queue, card)
        
        return {vars = {card.ability.extra.mult}}
    end,

    calculate = function(self, card, context)
        if context.initial_scoring_step or context.forcetrigger then
            return {
                mult = lenient_bignum(card.ability.extra.mult)
            }
        end
    end
}
SMODS.Joker{ --Piglin Brute
    key = "piglinbrute",
    config = {
        extra = {
            xmult = 1,
            scale = 2
        }
    },
    loc_txt = {
        ['name'] = 'Piglin Brute',
        ['text'] = {
            [1] = 'This Joker gains {X:red,C:white}X#2#{} Mult',
            [2] = 'if played hand contains',
            [3] = 'a {C:attention}Straight Flush{}',
            [4] = '{C:inactive}(Currently {}{X:red,C:white}X#1#{}{C:inactive} Mult){}'
        },
        ['unlock'] = {
            [1] = 'Unlocked by default.'
        }
    },
    pos = {
        x = 1,
        y = 7
    },
    display_size = {
        w = 71 * 1, 
        h = 95 * 1
    },
    cost = 6,
    rarity = 3,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = true,
    perishable_compat = false,
    unlocked = true,
    discovered = true,
    atlas = 'CustomJokers',
    
    loc_vars = function(self, info_queue, card)
        
        return {vars = {card.ability.extra.xmult, card.ability.extra.scale}}
    end,
    
    calculate = function(self, card, context)
        if context.before and context.cardarea == G.jokers  and not context.blueprint then
            if next(context.poker_hands["Straight Flush"]) then
                return {
                    func = function ()
                        SMODS.scale_card(card, {
                            ref_table = card.ability.extra,
                            ref_value = "xmult",
                            scalar_value = "scale",
                            message_colour = G.C.RED
                        })
                    end
                }
            end
        end
        if context.cardarea == G.jokers and context.joker_main then
            return {
                Xmult = lenient_bignum(card.ability.extra.xmult)
            }
        end
        if context.forcetrigger then
            return {
                func = function ()
                    SMODS.scale_card(card, {
                        ref_table = card.ability.extra,
                        ref_value = "xmult",
                        scalar_value = "scale",
                        no_message = true
                    })
                end,
                Xmult = lenient_bignum(card.ability.extra.xmult)
            }
        end
    end
}
SMODS.Joker{ --witherskeleton
    key = "witherskeleton",
    config = {
        extra = {
        }
    },
    loc_txt = {
        ['name'] = 'Wither Skeleton',
        ['text'] = {
            [1] = 'Convert each played',
            [2] = 'cards into {C:spades}Spades{}'
        },
        ['unlock'] = {
            [1] = 'Unlocked by default.'
        }
    },
    pos = {
        x = 4,
        y = 11
    },
    display_size = {
        w = 71 * 1, 
        h = 95 * 1
    },
    cost = 5,
    rarity = 2,
    blueprint_compat = false,
    eternal_compat = true,
    perishable_compat = true,
    unlocked = true,
    discovered = true,
    atlas = 'CustomJokers',
    
    calculate = function(self, card, context)
        if context.before then
            for k, v in ipairs(context.full_hand) do
                G.E_MANAGER:add_event(Event({
                    func = function()
                        assert(SMODS.change_base(v, "Spades", nil))
                        return true
                    end
                 }))
            end
            return {
                message = 'Withered!'
            }
        end
    end
}
SMODS.Joker{ --blaze
    key = "blaze",
    config = {
        extra = {
        }
    },
    loc_txt = {
        ['name'] = 'Blaze',
        ['text'] = {
            [1] = 'if played hand contains a {C:attention}Three of a Kind{},',
            [2] = 'create 3 {C:attention}Strength{} Tarots' -- oops! all 3oak synergies
        },
        ['unlock'] = {
            [1] = 'Unlocked by default.'
        }
    },
    pos = {
        x = 5, 
        y = 11
    },
    display_size = {
        w = 71 * 1, 
        h = 95 * 1
    },
    cost = 6,
    rarity = 2,
    blueprint_compat = true,
    eternal_compat = true,
    perishable_compat = true,
    unlocked = true,
    discovered = true,
    atlas = 'CustomJokers',
    
    loc_vars = function(self, info_queue, card)
        
    end,
    
    calculate = function(self, card, context)
        if context.cardarea == G.jokers and context.joker_main  then
            if next(context.poker_hands["Three of a Kind"]) then
                for i = 1, math.min(3, G.consumeables.config.card_limit - #G.consumeables.cards) do
                    G.E_MANAGER:add_event(Event({
                        trigger = 'after',
                        delay = 0.4,
                        func = function()
                            play_sound('timpani')
                            SMODS.add_card({ set = 'Tarot', key = 'c_strength'})                       
                            card:juice_up(0.3, 0.5)
                            return true
                        end
                    }))
                end
            end
        end
    end
}
SMODS.Joker{ --shulker
    key = "shulker",
    config = {
        extra = {
        }
    },
    loc_txt = {
        ['name'] = 'Shulker',
        ['text'] = {
            [1] = 'At the end of shop,',
            [2] = 'turns all held consumables',
            [3] = 'into {C:dark_edition}Negative{} Edition'
        },
        ['unlock'] = {
            [1] = 'Unlocked by default.'
        }
    },
    pos = {
        x = 6,
        y = 11
    },
    display_size = {
        w = 71 * 1, 
        h = 95 * 1
    },
    cost = 7,
    rarity = 3,
    blueprint_compat = false,
    eternal_compat = true,
    perishable_compat = true,
    unlocked = true,
    discovered = true,
    atlas = 'CustomJokers',
    
    calculate = function(self, card, context)
        if context.ending_shop  and not context.blueprint then
			for i, v in pairs(G.consumeables.cards) do
				if not v.edition or not v.edition.negative then
                G.E_MANAGER:add_event(Event({
                    func = function()
                        local card = v
                        card:set_edition("e_negative", true)
                        card:add_to_deck()
                        return true
                    end
                }))
				end
			end
        end
    end
}


SMODS.Joker{ --Wither
    key = "wither",
    config = {
        extra = {
            xmult = 1,
            xmult_mod = 4
        }
    },
    loc_txt = {
        ['name'] = 'Wither',
        ['text'] = {
            [1] = 'This Joker gains {X:red,C:white}X#2#{} Mult',
            [2] = 'if played hand contains exactly',
            [3] = '3 scoring {C:spades}Spades{}',
            [4] = '{C:inactive}(Currently{} {X:red,C:white}X#1#{} {C:inactive}Mult){}'
        },
        ['unlock'] = {
            [1] = 'Unlocked by default.'
        }
    },
    pos = {
        x = 7,
        y = 13
    },
    display_size = {
        w = 71 * 1, 
        h = 95 * 1
    },
    cost = 20,
    rarity = 4,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = true,
    perishable_compat = false,
    unlocked = true,
    discovered = true,
    atlas = 'CustomJokers',

    in_pool = function(self, args)
        return (
            not args 
            or args.source ~= 'sho' 
            or args.source == 'buf' or args.source == 'jud' or args.source == 'rif' or args.source == 'rta' or args.source == 'sou' or args.source == 'uta' or args.source == 'wra'
        )
        and true
    end,
    
    loc_vars = function(self, info_queue, card)
        
        return {vars = {card.ability.extra.xmult, card.ability.extra.xmult_mod}}
    end,
    
    calculate = function(self, card, context)
        if context.before and context.cardarea == G.jokers  and not context.blueprint then
            if (function()
                local count = 0
                for _, playing_card in pairs(context.scoring_hand or {}) do
                    if playing_card:is_suit("Spades") then
                        count = count + 1
                    end
                end
                return count == 3
            end)() then
                return {
                    func = function ()
                        SMODS.scale_card(card, {
                            ref_table = card.ability.extra,
                            ref_value = "xmult",
                            scalar_value = "xmult_mod",
                            message_colour = G.C.RED
                        })
                    end
                }
            end
        end
        if context.cardarea == G.jokers and context.joker_main  then
            return {
                Xmult = lenient_bignum(card.ability.extra.xmult)
            }
        end
        if context.forcetrigger then
            return {
                SMODS.scale_card(card, {
                    ref_table = card.ability.extra,
                    ref_value = "xmult",
                    scalar_value = "xmult_mod",
                    no_message = true
                }),
                Xmult = lenient_bignum(card.ability.extra.xmult)
            }
        end
    end
}

