-- peak content

SMODS.Joker{ --Bing Bong
    key = "bingbong",
    config = {
        extra = {
            remain = 5,
            joker_slots0 = 1
        }
    },
    loc_txt = {
        ['name'] = 'Bing Bong',
        ['text'] = {
            [1] = '{C:green}i am bing bong{} {C:inactive}(#1#){}'
        },
        ['unlock'] = {
            [1] = 'Unlocked by default.'
        }
    },
    pos = {
        x = 8,
        y = 9
    },
    display_size = {
        w = 71 * 1, 
        h = 95 * 1
    },
    cost = 3,
    rarity = 1,
    blueprint_compat = false,
    eternal_compat = false,
    perishable_compat = false,
    unlocked = true,
    discovered = true,
    atlas = 'CustomJokers',
    
    loc_vars = function(self, info_queue, card)
        
        return {vars = {card.ability.extra.remain}}
    end,
    
    calculate = function(self, card, context)
        if context.ante_change  and not context.blueprint then
            return {
                func = function()
                    card.ability.extra.remain = (card.ability.extra.remain - 1) or 0
                        while to_big(card.ability.extra.remain) <= to_big(0) do
                            card_eval_status_text(context.blueprint_card or card, 'extra', nil, nil, nil, {message = "You Peaked!", colour = G.C.DARK_EDITION})
                            G.jokers.config.card_limit = G.jokers.config.card_limit + 1
                            card.ability.extra.remain = math.min(card.ability.extra.remain + 5, 5)
                        end
                    return true
                end
            }
        end
    end
}
SMODS.Joker{ --Fanny pack
    key = "fannypack",
    config = {
        extra = {
			immutable = {
                slots = 2
			}
        }
    },
    loc_txt = {
        ['name'] = 'Fanny pack',
        ['text'] = {
            [1] = '{C:attention}+#1#{} Consumable slots'
        },
        ['unlock'] = {
            [1] = 'Unlocked by default.'
        }
    },
    pos = {
        x = 8,
        y = 13
    },
    display_size = {
        w = 71 * 1, 
        h = 95 * 1
    },
    cost = 4,
    rarity = 1,
    blueprint_compat = false,
    eternal_compat = true,
    perishable_compat = false,
    unlocked = true,
    discovered = true,
    atlas = 'CustomJokers',

    loc_vars = function(self, info_queue, card)
        
        return {vars = {card.ability.extra.immutable.slots}}
    end,

    calculate = function(self, card, context)
        if context.forcetrigger then
            G.E_MANAGER:add_event(Event({func = function()
                G.consumeables.config.card_limit = G.consumeables.config.card_limit + card.ability.extra.immutable.slots
                return true
            end }))
        end
    end,
    
    add_to_deck = function(self, card, from_debuff)
        G.E_MANAGER:add_event(Event({func = function()
            G.consumeables.config.card_limit = G.consumeables.config.card_limit + card.ability.extra.immutable.slots
            return true
        end }))
    end,
    
    remove_from_deck = function(self, card, from_debuff)
        G.E_MANAGER:add_event(Event({func = function()
            G.consumeables.config.card_limit = G.consumeables.config.card_limit - card.ability.extra.immutable.slots
            return true
        end }))
    end
}
SMODS.Joker{ --Backpack
    key = "backpack",
    config = {
        extra = {
			immutable = {
                slots = 4
			}
        }
    },
    loc_txt = {
        ['name'] = 'Backpack',
        ['text'] = {
            [1] = '{C:attention}+#1#{} Consumable slots'
        },
        ['unlock'] = {
            [1] = 'Unlocked by default.'
        }
    },
    pos = {
        x = 9,
        y = 13
    },
    display_size = {
        w = 71 * 1, 
        h = 95 * 1
    },
    cost = 7,
    rarity = 2,
    blueprint_compat = false,
    eternal_compat = true,
    perishable_compat = false,
    unlocked = true,
    discovered = true,
    atlas = 'CustomJokers',

    loc_vars = function(self, info_queue, card)
        
        return {vars = {card.ability.extra.immutable.slots}}
    end,

    calculate = function(self, card, context)
        if context.forcetrigger then
            G.E_MANAGER:add_event(Event({func = function()
                G.consumeables.config.card_limit = G.consumeables.config.card_limit + card.ability.extra.immutable.slots
                return true
            end }))
        end
    end,
    
    add_to_deck = function(self, card, from_debuff)
        G.E_MANAGER:add_event(Event({func = function()
            G.consumeables.config.card_limit = G.consumeables.config.card_limit + card.ability.extra.immutable.slots
            return true
        end }))
    end,
    
    remove_from_deck = function(self, card, from_debuff)
        G.E_MANAGER:add_event(Event({func = function()
            G.consumeables.config.card_limit = G.consumeables.config.card_limit - card.ability.extra.immutable.slots
            return true
        end }))
    end
}
SMODS.Joker{ --coconut
    key = "coconut",
    config = {
        extra = {
            hand_size_increase = '1',
            chips = 125
        }
    },
    loc_txt = {
        ['name'] = 'Coconut',
        ['text'] = {
            [1] = '{C:blue}+#1#{} Chips',
            [2] = '{C:attention}-1{} Hand Size'
        },
        ['unlock'] = {
            [1] = 'Unlocked by default.'
        }
    },
    pos = {
        x = 9,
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
    
    loc_vars = function(self, info_queue, card)
        
        return {vars = {card.ability.extra.chips}}
    end,
    
    calculate = function(self, card, context)
        if context.cardarea == G.jokers and context.joker_main or context.forcetrigger then
            return {
                chips = lenient_bignum(card.ability.extra.chips)
            }
        end
    end,
    
    add_to_deck = function(self, card, from_debuff)
        G.hand:change_size(-1)
    end,
    
    remove_from_deck = function(self, card, from_debuff)
        G.hand:change_size(1)
    end
}

SMODS.Joker{ --lollipop
    key = "lollipop",
    config = {
        extra = {
        }
    },
    loc_txt = {
        ['name'] = 'Lollipop',
        ['text'] = {
            [1] = 'When this card is sold,',
            [2] = 'apply {C:dark_edition}Polychrome{} and {C:dark_edition}Rental{}',
            [3] = 'to adjacent Jokers'
        },
        ['unlock'] = {
            [1] = 'Unlocked by default.'
        }
    },
    pos = {
        x = 8,
        y = 12
    },
    display_size = {
        w = 71 * 1, 
        h = 95 * 1
    },
    cost = 5,
    rarity = 2,
    blueprint_compat = false,
    eternal_compat = false,
    perishable_compat = true,
    unlocked = true,
    discovered = true,
    atlas = 'CustomJokers',

    in_pool = function(self, args)
        return (
            not args 
            or args.source ~= 'jud' and args.source ~= 'rif' 
            or args.source == 'sho' or args.source == 'buf' or args.source == 'rta' or args.source == 'sou' or args.source == 'uta' or args.source == 'wra'
        )
        and true
    end,
    loc_vars = function(self, info_queue, card)
        info_queue[#info_queue + 1] = G.P_CENTERS.e_polychrome
    end,
    calculate = function(self, card, context)
		if
			(context.selling_self and not context.retrigger_joker and not context.blueprint_card)
		then
			for i = 1, #G.jokers.cards do
				if G.jokers.cards[i] == card then
					if i > 1 then
						G.jokers.cards[i - 1]:set_edition({ polychrome = true })
						G.jokers.cards[i - 1].ability.rental = true
					end
					if i < #G.jokers.cards then
						G.jokers.cards[i + 1]:set_edition({ polychrome = true })
						G.jokers.cards[i + 1].ability.rental = true
					end
				end
			end
		end
    end
}

SMODS.Joker{ --purple shroomberry
    key = "purpleshroomberry",
    config = {
        extra = {
        }
    },
    loc_txt = {
        ['name'] = 'Purple Shroomberry',
        ['text'] = {
            [1] = 'When this card is sold,',
            [2] = 'randomize {C:dark_edition}Sticker{} and {C:dark_edition}Edition{}',
            [3] = 'to Joker to the {C:attention}right{}'
        },
        ['unlock'] = {
            [1] = 'Unlocked by default.'
        }
    },
    pos = {
        x = 3,
        y = 17 -- we have come a long way.
    },
    display_size = {
        w = 71 * 1, 
        h = 95 * 1
    },
    cost = 2,
    rarity = 1,
    blueprint_compat = false,
	demicolon_compat = true,
    eternal_compat = false,
    perishable_compat = true,
    unlocked = true,
    discovered = true,
    atlas = 'CustomJokers',

    in_pool = function(self, args)
        return (
            not args 
            or args.source ~= 'jud' and args.source ~= 'rif' 
            or args.source == 'sho' or args.source == 'buf' or args.source == 'rta' or args.source == 'sou' or args.source == 'uta' or args.source == 'wra'
        )
        and true
    end,
    loc_vars = function(self, info_queue, card)
        info_queue[#info_queue + 1] = G.P_CENTERS.e_polychrome
    end,
    calculate = function(self, card, context)
		if
			(context.selling_self and not context.retrigger_joker and not context.blueprint_card) or context.forcetrigger
		then
			for i = 1, #G.jokers.cards do
				if G.jokers.cards[i] == card then
					if i < #G.jokers.cards then
                        G.E_MANAGER:add_event(Event({
                            trigger = 'after',
                            delay = 0.1,
                            func = function()
                                local edition = pseudorandom_element({'e_foil','e_holo','e_polychrome','e_negative'}, 'random edition')
                                G.jokers.cards[i + 1]:set_edition(edition, true)
                                return true
                            end
                        }))
                        G.E_MANAGER:add_event(Event({
                            trigger = 'after',
                            delay = 0.1,
                            func = function()
                                local sticker = pseudorandom_element({'eternal', 'perishable', 'rental'}, 'random sticker')

                                G.jokers.cards[i + 1].ability.eternal = nil
                                G.jokers.cards[i + 1].ability.perishable = nil
                                G.jokers.cards[i + 1].ability.rental = nil
                                
                                G.jokers.cards[i + 1].ability[sticker] = true
                                return true
                            end
                        }))
					end
				end
			end
		end
    end
}


SMODS.Joker{ --Sports drink
    key = "sportsdrink",
    config = {
        extra = {
            xchips = 2.5,
            xchipsmod = 0.05
        }
    },
    loc_txt = {
        ['name'] = 'Sports drink',
        ['text'] = {
            [1] = 'If remaining hands is less than {C:blue}2{},',
            [2] = '{X:blue,C:white}X#1#{} Chips and {X:blue,C:white}-X#2#{} afterwards',
        },
        ['unlock'] = {
            [1] = 'Unlocked by default.'
        }
    },
    pos = {
        x = 0,
        y = 13 -- holy moly
    },
    display_size = {
        w = 71 * 1, 
        h = 95 * 1
    },
    cost = 5,
    rarity = 2,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = false,
    perishable_compat = true,
    unlocked = true,
    discovered = true,
    atlas = 'CustomJokers',
    
    loc_vars = function(self, info_queue, card)
        
        return {vars = {card.ability.extra.xchips, card.ability.extra.xchipsmod}}
    end,
    
    calculate = function(self, card, context)
        if context.forcetrigger then
            return {
                x_chips = lenient_bignum(card.ability.extra.xchips)
            }
        end
        if context.cardarea == G.jokers and context.joker_main  then
            if to_big(G.GAME.current_round.hands_left) < to_big(2) then
                return {
                    x_chips = lenient_bignum(card.ability.extra.xchips)
                }
            end
        end
        if context.after and context.cardarea == G.jokers  and not context.blueprint then
            if to_big(G.GAME.current_round.hands_left) < to_big(2) then
                if to_big(card.ability.extra.xchips) > to_big(card.ability.extra.xchipsmod) + to_big(1) then
                    return {
                        func = function()
                            card.ability.extra.xchips = math.max(0, (card.ability.extra.xchips) - card.ability.extra.xchipsmod)
                            return true
                        end,
                        card_eval_status_text(context.blueprint_card or card, 'extra', nil, nil, nil, {message = "-"..tostring(card.ability.extra.xchipsmod), colour = G.C.BLUE})
                    }
                else
                    return {
                        func = function()
                            local target_joker = card
                        
                        if target_joker then
                            if target_joker.ability.eternal then
                                target_joker.ability.eternal = nil
                            end
                            target_joker.getting_sliced = true
                            G.E_MANAGER:add_event(Event({
                                func = function()
                                    target_joker:start_dissolve({G.C.RED}, nil, 1.6)
                                    return true
                                end
                            }))
                            card_eval_status_text(context.blueprint_card or card, 'extra', nil, nil, nil, {message = localize('k_eaten_ex'), colour = G.C.RED})
                        end
                        return true
                    end
                    }
                end
            end
        end
    end
}

SMODS.Joker{ --Rescue Claw
    key = "rescueclaw",
    config = {
        extra = {
            skipped = 0
        }
    },
    loc_txt = {
        ['name'] = 'Rescue Claw',
        ['text'] = {
            [1] = 'Reduce Blind Requirement by {C:attention}20%{}',
            [2] = 'once for every time you skipped a {C:attention}Blind{}',
            [3] = '{C:inactive}(Currently{} {C:attention}#1#{} {C:inactive}Blind(s) skipped){}'
        },
        ['unlock'] = {
            [1] = 'Unlocked by default.'
        }
    },
    pos = {
        x = 0,
        y = 17
    },
    display_size = {
        w = 71 * 1, 
        h = 95 * 1
    },
    cost = 6,
    rarity = 2,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = false,
    perishable_compat = false,
    unlocked = true,
    discovered = true,
    atlas = 'CustomJokers',
    
    loc_vars = function(self, info_queue, card)
        
        return {vars = {card.ability.extra.skipped}}
    end,
    
    calculate = function(self, card, context)
        if context.skip_blind then
            card.ability.extra.skipped = card.ability.extra.skipped + 1
            return {
                message = localize('k_upgrade_ex')
            }
        end
        if context.setting_blind or context.forcetrigger then
                return {
                    func = function()
						card_eval_status_text(context.blueprint_card or card, 'extra', nil, nil, nil, {message = 'Glided!', colour = G.C.GREEN})
						G.GAME.blind.chips = G.GAME.blind.chips * (lenient_bignum(0.8) ^ lenient_bignum(card.ability.extra.skipped))
						G.GAME.blind.chip_text = number_format(G.GAME.blind.chips)
						G.HUD_blind:recalculate()
                    end
                }
        end
    end
}

SMODS.Joker{ -- Shelf fungus
    key = "shelffungus",
    config = {
        extra = {

        }
    },
    loc_txt = {
        ['name'] = 'Shelf Fungus',
        ['text'] = {
            [1] = '{C:attention}-8%{} Blind Requirement',
            [2] = 'for each {C:diamonds}light-suited{} card',
            [3] = 'discarded this round',
        },
        ['unlock'] = {
            [1] = 'Unlocked by default.'
        }
    },
    pos = {
        x = 8,
        y = 16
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
    perishable_compat = true,
    unlocked = true,
    discovered = true,
    atlas = 'CustomJokers',
    
    loc_vars = function(self, info_queue, card)
        
        return {vars = {card.ability.extra.active}}
    end,
    
    calculate = function(self, card, context)
        if context.discard then
            if context.other_card:is_suit("Hearts") or context.other_card:is_suit("Diamonds") then
                return {
                    func = function()
                        if G.GAME.blind.in_blind then
                            card_eval_status_text(context.blueprint_card or card, 'extra', nil, nil, nil, {message = '-8%', colour = G.C.GREEN})
                            G.GAME.blind.chips = G.GAME.blind.chips * 0.92
                            G.GAME.blind.chip_text = number_format(G.GAME.blind.chips)
                            G.HUD_blind:recalculate()
                            return true
                        end
                    end
                }
            end
        end
        if context.forcetrigger then
            return {
                func = function()
                    if G.GAME.blind.in_blind then
                        card_eval_status_text(context.blueprint_card or card, 'extra', nil, nil, nil, {message = '-8%', colour = G.C.GREEN})
                        G.GAME.blind.chips = G.GAME.blind.chips * 0.92
                        G.GAME.blind.chip_text = number_format(G.GAME.blind.chips)
                        G.HUD_blind:recalculate()
                        return true
                    end
                end
            }
        end
    end
}

SMODS.Joker{ -- Fortified Milk
    key = "fortmilk",
    config = {
        extra = {
			active = 0
        }
    },
    loc_txt = {
        ['name'] = 'Fortified Milk',
        ['text'] = {
            [1] = 'At the end of round,',
            [2] = 'if scored chips is less than required,',
            [3] = '{C:attention}prevents death{} until the end of this ante',
            [4] = 'and {C:red}self-destructs{} afterwards'
        },
        ['unlock'] = {
            [1] = 'Unlocked by default.'
        }
    },
    pos = {
        x = 7,
        y = 12
    },
    display_size = {
        w = 71 * 1, 
        h = 95 * 1
    },
    cost = 6,
    rarity = 2,
    blueprint_compat = false,
    eternal_compat = false,
    perishable_compat = true,
    unlocked = true,
    discovered = true,
    atlas = 'CustomJokers',
    
    loc_vars = function(self, info_queue, card)
        
        return {vars = {card.ability.extra.active}}
    end,
    
    calculate = function(self, card, context)
		if context.game_over then
            card.ability.extra.active = 1
            return {
                message = localize('k_saved_ex'),
                saved = "Saved by Fortified Milk",
                colour = G.C.RED
            }
        end
        if context.ante_change  and not context.blueprint then
            if to_big(card.ability.extra.active) ~= to_big(0) then
                return {
                    func = function()
                        local target_joker = card
                        
                        if target_joker then
                            target_joker.getting_sliced = true
                            G.E_MANAGER:add_event(Event({
                                func = function()
                                    target_joker:start_dissolve({G.C.RED}, nil, 1.6)
                                    return true
                                end
                            }))
                        end
                        return true
                    end
                }
            end
        end
    end
}

SMODS.Joker{ --Yellow Winterberry
    key = "yellowwinterberry",
    config = {
        extra = {
            xmult = 3
        }
    },
    loc_txt = {
        ['name'] = 'Yellow Winterberry',
        ['text'] = {
            [1] = 'Each held in hand {C:planet}Planets{}',
            [2] = 'give {X:red,C:white}X#1#{} Mult on the',
            [3] = 'last hand of the round',
        },
        ['unlock'] = {
            [1] = 'Unlocked by default.'
        }
    },
    pos = {
        x = 9,
        y = 16
    },
    display_size = {
        w = 71 * 1, 
        h = 95 * 1
    },
    cost = 7,
    rarity = 3,
    blueprint_compat = true,
    demicolon_compat = true,
    eternal_compat = true,
    perishable_compat = true,
    unlocked = true,
    discovered = true,
    atlas = 'CustomJokers',
    
    loc_vars = function(self, info_queue, card)
        
        return {vars = {lenient_bignum(card.ability.extra.xmult)}}
    end,
    
    calculate = function(self, card, context)
        if context.other_consumeable and to_big(G.GAME.current_round.hands_left) == to_big(0) -- bloonlatro carried hard
            and context.other_consumeable.ability.set == "Planet"
            and not context.other_consumeable.debuff then
            return {
                x_mult = lenient_bignum(card.ability.extra.xmult),
                message_card = context.other_consumeable
            }
        end
		if context.forcetrigger then
            return {
                 Xmult = lenient_bignum(card.ability.extra.xmult)
            }
		end
    end,
}
SMODS.Joker{ --Ancient idol
    key = "ancientidol",
    config = {
        extra = {
            slot_change = '1',
            xmult = 2.5
        }
    },
    loc_txt = {
        ['name'] = 'Ancient idol',
        ['text'] = {
            [1] = '{C:red}-1{} consumable slot',
            [2] = 'Each {C:attention}#2#{} held in hand',
            [3] = 'give {X:red,C:white}X#1#{} Mult',
            [4] = '{C:inactive}rank changes every round{}'
        },
        ['unlock'] = {
            [1] = 'Unlocked by default.'
        }
    },
    pos = {
        x = 9,
        y = 9
    },
    display_size = {
        w = 71 * 1, 
        h = 95 * 1
    },
    cost = 9,
    rarity = 3,
    blueprint_compat = true,
    demicolon_compat = true,
    eternal_compat = true,
    perishable_compat = true,
    unlocked = true,
    discovered = true,
    atlas = 'CustomJokers',
    
    loc_vars = function(self, info_queue, card)
        
        return {vars = {lenient_bignum(card.ability.extra.xmult), localize((G.GAME.current_round.idol_card or {}).rank or 'Ace', 'ranks')}}
    end,
    
    calculate = function(self, card, context)
        if context.individual and context.cardarea == G.hand and not context.end_of_round  then
            if context.other_card:get_id() == G.GAME.current_round.idol_card.id then
                return {
                    Xmult = lenient_bignum(card.ability.extra.xmult)
                }
            end
        end
        if context.end_of_round and context.game_over == false and context.main_eval  and not context.blueprint then
            G.GAME.current_round.idol_card.rank = 'Ace'
            local valid_cards = {}
            for k, v in ipairs(G.playing_cards) do
                if not SMODS.has_no_rank(v) then
                    valid_cards[#valid_cards+1] = v
                end
            end
            if valid_cards[1] then 
                local idol_card = pseudorandom_element(valid_cards, pseudoseed('idol'..G.GAME.round_resets.ante))
                G.GAME.current_round.idol_card.rank = idol_card.base.value
                G.GAME.current_round.idol_card.id = idol_card.base.id
            end
        end
		if context.forcetrigger then
            return {
                 Xmult = lenient_bignum(card.ability.extra.xmult)
            }
		end
    end,
    
    add_to_deck = function(self, card, from_debuff)
        G.E_MANAGER:add_event(Event({func = function()
            G.consumeables.config.card_limit = math.max(0, G.consumeables.config.card_limit - 1)
            return true
        end }))
    end,
    
    remove_from_deck = function(self, card, from_debuff)
        G.E_MANAGER:add_event(Event({func = function()
            G.consumeables.config.card_limit = G.consumeables.config.card_limit + 1
            return true
        end }))
    end
}

SMODS.Joker{ -- Cure all
    key = "cureall",
    config = {
        extra = {
            rounds = 3
        }
    },
    loc_txt = {
        ['name'] = 'Cure All',
        ['text'] = {
            [1] = 'Prevents death {C:attention}#1#{} times',
            [2] = 'Remove all held Jokers\' stickers',
            [3] = 'when death is prevented or',
            [4] = 'when this card is sold'
        },
        ['unlock'] = {
            [1] = 'Unlocked by default.'
        }
    },
    pos = {
        x = 1,
        y = 17
    },
    soul_pos = {
        x = 2,
        y = 17
    },
    display_size = {
        w = 71 * 1, 
        h = 95 * 1
    },
    cost = 20,
    rarity = 4,
    blueprint_compat = false,
    eternal_compat = false,
    perishable_compat = true,
    unlocked = true,
    discovered = true,
    atlas = 'CustomJokers',
    
    loc_vars = function(self, info_queue, card)
        
        return {vars = {card.ability.extra.rounds}}
    end,
    
    calculate = function(self, card, context)
		if context.game_over then
            if to_big(card.ability.extra.rounds) > to_big(1) then
                card.ability.extra.rounds = card.ability.extra.rounds - 1
            else
                local target_joker = card
                if target_joker then
                    target_joker.getting_sliced = true
                    G.E_MANAGER:add_event(Event({
                        func = function()
                            target_joker:start_dissolve({G.C.RED}, nil, 1.6)
                            return true
                        end
                    }))
                end
            end
            for i = 1, #G.jokers.cards do
                G.jokers.cards[i].ability.eternal = nil
                G.jokers.cards[i].ability.perishable = nil
                G.jokers.cards[i].ability.rental = nil
            end
            return {
                message = localize('k_saved_ex'),
                saved = "Saved by Cure All",
                colour = G.C.RED
            }
        end

        if context.selling_card and context.card == card then
            for i = 1, #G.jokers.cards do
                G.jokers.cards[i].ability.eternal = nil
                G.jokers.cards[i].ability.perishable = nil
                G.jokers.cards[i].ability.rental = nil
            end
        end
    end
}

