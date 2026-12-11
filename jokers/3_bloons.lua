if Cryptid then --Cryptlib
SMODS.Joker{ --antibloon
    key = "antibloon",
    config = {
        extra = {
            round = 3
        }
    },
    loc_txt = {
        ['name'] = 'The Anti-Bloon',
        ['text'] = {
            [1] = '{C:attention}Force-trigger{} adjacent Jokers',
            [2] = 'after {C:attention}#1#{} hands played',
            [3] = '{C:inactive}best support tower{}'
        },
        ['unlock'] = {
            [1] = 'Unlocked by default.'
        }
    },
    pos = {
        x = 7,
        y = 16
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

    loc_vars = function(self, info_queue, card)
        return {vars = {card.ability.extra.round}}
    end,
    
    calculate = function(self, card, context)
        if context.joker_main then
            card.ability.extra.round = card.ability.extra.round - 1
            while to_big(card.ability.extra.round) <= to_big(0) do
                card.ability.extra.round = math.min(card.ability.extra.round + 3, 3)
                for i = 1, #G.jokers.cards do
                    if G.jokers.cards[i] == card then
                        local left = G.jokers.cards[i - 1]
                        local right = G.jokers.cards[i + 1]
                        if left and right then
                            local results1 = Cryptid.forcetrigger(left, context) or Spectrallib.get_forcetrigger_results(left, context) or nil
                            local results2 = Cryptid.forcetrigger(right, context) or Spectrallib.get_forcetrigger_results(right, context) or nil
                            if results1 and results1.jokers and results2 and results2.jokers then
                                local both = results1.jokers
                                while type(both.extra) == "table" do -- "neat little trick" learnt from gemini
                                    both = both.extra
                                end
                                both.extra = results2.jokers
                                return results1.jokers
                            elseif results1 and results1.jokers then
                                return results1.jokers
                            elseif results2 and results2.jokers then
                                return results2.jokers
                            end
                        elseif left then
                            local results1 = Cryptid.forcetrigger(left, context) or Spectrallib.get_forcetrigger_results(left, context) or nil
                            if results1 and results1.jokers then
                                return results1.jokers
                            end
                        elseif right then
                            local results2 = Cryptid.forcetrigger(right, context) or Spectrallib.get_forcetrigger_results(right, context) or nil
                            if results2 and results2.jokers then
                                return results2.jokers
                            end
                        end
                    end
                end
            end
        end
    end
}
end

SMODS.Joker{ --Bloon Exclusion Zone (v38-53)
    key = "bez",
    config = {
        extra = {
            scored = 0,
            pb_mult = 6,
            perma_mult = 0
        }
    },
    loc_txt = {
        ['name'] = 'Bloon Exclusion Zone (v38-53)',
        ['text'] = {
            [1] = 'Every scored {C:spades}Spades{}',
            [2] = 'permanently gains {C:red}+#1#{} Mult'
        },
        ['unlock'] = {
            [1] = 'Unlocked by default.'
        }
    },
    pos = {
        x = 6,
        y = 0
    },
    display_size = {
        w = 71 * 1, 
        h = 95 * 1
    },
    cost = 8,
    rarity = 2,
    blueprint_compat = true,
    eternal_compat = true,
    perishable_compat = true,
    unlocked = true,
    discovered = true,
    atlas = 'CustomJokers',

    loc_vars = function(self, info_queue, card)
        return {vars = {card.ability.extra.pb_mult}}
    end,
	
    calculate = function(self, card, context)
        if context.individual and context.cardarea == G.play  then
            if context.other_card:is_suit("Spades") then
                context.other_card.ability.perma_mult = lenient_bignum(context.other_card.ability.perma_mult or 0)
                context.other_card.ability.perma_mult = lenient_bignum(context.other_card.ability.perma_mult + card.ability.extra.pb_mult)
                return {
                    extra = { message = localize('k_upgrade_ex'), colour = G.C.MULT }, card = card
                }
            end
        end
    end
}
SMODS.Joker{ --Bloonchipper
    key = "bloonchipper",
    config = {
        extra = {
            discard = 0,
            discardmod = 1,
            round = 0
        }
    },
    loc_txt = {
        ['name'] = 'Bloonchipper',
        ['text'] = {
            [1] = '{C:red}+#1#{} discard(s)',
            [2] = 'when {C:attention}Blind{} is selected',
            [3] = 'Increase by {C:red}+#2#{} each {C:attention}Ante{}'
        },
        ['unlock'] = {
            [1] = ''
        }
    },
    pos = {
        x = 7,
        y = 0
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
        return {vars = {card.ability.extra.discard, card.ability.extra.discardmod}}
    end,

    calculate = function(self, card, context)
        if context.end_of_round and context.main_eval and G.GAME.blind.boss  and not context.blueprint then
            return {
                func = function()
                    SMODS.scale_card(card, {
                        ref_table = card.ability.extra,
                        ref_value = "discard",
                        scalar_value = "discardmod",
                    })
                end
            }
        end
        if context.setting_blind  then
                return {
                    func = function()
                card_eval_status_text(context.blueprint_card or card, 'extra', nil, nil, nil, {message = "+"..tostring(card.ability.extra.discard).." Discard", colour = G.C.ORANGE})
                G.GAME.current_round.discards_left = G.GAME.current_round.discards_left + lenient_bignum(card.ability.extra.discard)
                return true
            end
                }
        end
        if context.forcetrigger then
          return {
            func = function()
                SMODS.scale_card(card, {
                    ref_table = card.ability.extra,
                    ref_value = "discard",
                    scalar_value = "discardmod",
                    no_message = true
                })
                card_eval_status_text(context.blueprint_card or card, 'extra', nil, nil, nil, {message = "+"..tostring(card.ability.extra.discard).." Discard", colour = G.C.ORANGE})
                G.GAME.current_round.discards_left = G.GAME.current_round.discards_left + lenient_bignum(card.ability.extra.discard)
                return true
            end
                }
        end
    end
}
SMODS.Joker{ --Boss Farming Guide
    key = "bossfarmingguide",
    config = {
        extra = {
            eor = 2,
        }
    },
    loc_txt = {
        ['name'] = 'Boss Farming Guide',
        ['text'] = {
            [1] = 'Earn {C:gold}$#1#{} at the end of round',
            [2] = 'Payout increases by {C:gold}$1{} for every {C:gold}$10{}',
            [3] = 'you have at the end of round'
        },
        ['unlock'] = {
            [1] = ''
        }
    },
    pos = {
        x = 8,
        y = 0
    },
    display_size = {
        w = 71 * 1, 
        h = 95 * 1
    },
    cost = 11,
    rarity = 3,
    blueprint_compat = false,
    demicoloncompat = true,
    eternal_compat = true,
    perishable_compat = false,
    unlocked = true,
    discovered = true,
    atlas = 'CustomJokers',

    loc_vars = function(self, info_queue, card)
        return {vars = {card.ability.extra.eor}}
    end,

    calculate = function(self, card, context)
        if context.end_of_round and context.game_over == false and context.main_eval and not context.blueprint then
                return {
                    func = function()
                    card.ability.extra.eor = lenient_bignum(card.ability.extra.eor) + lenient_bignum(math.floor(math.max(G.GAME.dollars / 10) , 0))
                    return true
                end,
                    message = localize('k_upgrade_ex'),
                    extra = {
                        colour = G.C.MONEY
                        }
                }
        end
        if context.forcetrigger then
            card.ability.extra.eor = lenient_bignum(card.ability.extra.eor) + lenient_bignum(math.floor(math.max(G.GAME.dollars / 10) , 0))
                return {
                    dollars = lenient_bignum(card.ability.extra.eor),
                }
        end
    end,

    calc_dollar_bonus = function(self, card)
        if to_big(card.ability.extra.eor) > to_big(0) then
            return lenient_bignum(card.ability.extra.eor)
        end
    end
}

SMODS.Joker{ --Carrier Flagship
    key = "carrierflagship",
    config = {
        extra = {
            chips = 3,
            odds = 3
        }
    },
    loc_txt = {
        ['name'] = 'Carrier Flagship',
        ['text'] = {
            [1] = 'Each played {C:clubs}Clubs{} has a',
            [2] = '{C:green}#2# in #3#{} chance to {X:blue,C:white}X#1#{} Chips',
            [3] = 'when scored',
            [4] = '{C:inactive}Let\'s go gambling!{}'
        },
        ['unlock'] = {
            [1] = 'Unlocked by default.'
        }
    },
    pos = {
        x = 1,
        y = 1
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
        local new_numerator, new_denominator = SMODS.get_probability_vars(card, 1, card.ability.extra.odds, 'j_sholium_carrierflagship') 
        return {vars = {card.ability.extra.chips, new_numerator, new_denominator}}
    end,

    calculate = function(self, card, context)
        if context.individual and context.cardarea == G.play then
            if context.other_card:is_suit("Clubs") then
                if SMODS.pseudorandom_probability(card, 'group_0_86561525', 1, card.ability.extra.odds, 'j_sholium_carrierflagship', false) then
                    return {
                      x_chips = lenient_bignum(card.ability.extra.chips)
                    }
                end
            end
        end
        if context.forcetrigger then
            return {
                x_chips = lenient_bignum(card.ability.extra.chips)
            }
        end
    end
}
SMODS.Joker{ --Cave Monkey
    key = "cavemonkey",
    loc_txt = {
        ['name'] = 'Cave Monkey',
        ['text'] = {
            [1] = 'Each {C:attention}Stone Card{}',
            [2] = 'become {C:dark_edition}Negative{} when played',
            [3] = '{C:inactive}Me Hit Rock{}'
        },
        ['unlock'] = {
            [1] = 'Unlocked by default.'
        }
    },
    pos = {
        x = 1,
        y = 6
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
    enhancement_gate = 'm_stone',
    unlocked = true,
    discovered = true,
    atlas = 'CustomJokers',

    calculate = function(self, card, context)
        if context.before then
            local check = false
            for k, v in ipairs(context.full_hand) do
                if SMODS.get_enhancements(v)["m_stone"] == true then
                    v:set_edition('e_negative', true)
                    -- v:juice_up()
                    check = true
                end
            end
            if check then
                card_eval_status_text(card, "extra", nil, nil, nil, { message = "Petrify!", colour = G.C.DARK_EDITION })
            end
        end
    end
}
SMODS.Joker{ --Cripple MOAB
    key = "cripplemoab",
    config = {
    },
    loc_txt = {
        ['name'] = 'Cripple MOAB (v37-49)',
        ['text'] = {
            [1] = '{C:attention}-28%{} Blind requirement this round',
            [2] = 'when a hand is played'
        },
        ['unlock'] = {
            [1] = 'Unlocked by default.'
        }
    },
    pos = {
        x = 6,
        y = 8
    },
    display_size = {
        w = 71 * 1, 
        h = 95 * 1
    },
    cost = 7,
    rarity = 3,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = false,
    perishable_compat = false,
    unlocked = true,
    discovered = true,
    atlas = 'CustomJokers',

    calculate = function(self, card, context)
        if context.cardarea == G.jokers and context.joker_main or context.forcetrigger then
            return {

                func = function()
                    if G.GAME.blind.in_blind then

                        card_eval_status_text(context.blueprint_card or card, 'extra', nil, nil, nil, {message = 'Crippled!', colour = G.C.GREEN})
                        G.GAME.blind.chips = G.GAME.blind.chips * 0.72
                        G.GAME.blind.chip_text = number_format(G.GAME.blind.chips)
                        G.HUD_blind:recalculate()
                        return true
                    end
                end
            }
        end
    end
}
SMODS.Joker{ --Free Dart Monkey
    key = "freedartmonkey",
    config = {
        extra = {
            chips = 30,
            mult = 2,
            cash = 1
        }
    },
    loc_txt = {
        ['name'] = 'Free Dart Monkey',
        ['text'] = {
            [1] = '{C:blue}+#1#{} Chips',
            [2] = '{C:red}+#2#{} Mult',
            [3] = 'Earn {C:gold}$#3#{} when bought'
        },
        ['unlock'] = {
            [1] = ''
        }
    },
    pos = {
        x = 9,
        y = 1
    },
    display_size = {
        w = 71 * 1, 
        h = 95 * 1
    },
    cost = 1,
    rarity = 1,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = true,
    perishable_compat = true,
    unlocked = true,
    discovered = true,
    atlas = 'CustomJokers',
    in_pool = function(self, args)
          return (
          not args 
          or args.source ~= 'buf' and args.source ~= 'jud' and args.source ~= 'rif' and args.source ~= 'rta' and args.source ~= 'sou' and args.source ~= 'uta' and args.source ~= 'wra' 
          or args.source == 'sho'
          )
          and true
      end,

    loc_vars = function(self, info_queue, card)
        return {vars = {card.ability.extra.chips, card.ability.extra.mult, card.ability.extra.cash}}
    end,

    calculate = function(self, card, context)
        if context.cardarea == G.jokers and context.joker_main or context.forcetrigger then
                return {
                    chips = lenient_bignum(card.ability.extra.chips),
                    extra = {
                        mult = lenient_bignum(card.ability.extra.mult)
                        }
                }
        end
        if context.buying_card and context.card.config.center.key == self.key and context.cardarea == G.jokers  then
                return {
                    dollars = lenient_bignum(card.ability.extra.cash)
                }
        end
    end
}
SMODS.Joker{ --Flavored Trades
    key = "flavoredtrades",
    config = {
        extra = {
            chips = 0,
            chipsmod = 1,
        }
    },
    loc_txt = {
        ['name'] = 'Flavored Trades',
        ['text'] = {
            [1] = 'At the end of shop, this Joker',
            [2] = 'gains {C:blue}+#3#{} Chip(s) for each {C:money}${} of',
            [3] = 'sell value of all held {C:attention}Jokers{}',
            [4] = '{C:inactive}(Currently {}{C:blue}+#1#{} {C:inactive}Chips, increases by {}{C:blue}+#2#{}{C:inactive}){}'
        },
        ['unlock'] = {
            [1] = ''
        }
    },
    pos = {
        x = 5,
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
    in_pool = function(self, args)
          return (
          not args 
          or args.source ~= 'buf' and args.source ~= 'jud' and args.source ~= 'rif' and args.source ~= 'rta' and args.source ~= 'sou' and args.source ~= 'uta' and args.source ~= 'wra' 
          or args.source == 'sho'
          )
          and true
      end,

    loc_vars = function(self, info_queue, card)
        local total = 0
            for k, v in ipairs(G.jokers and G.jokers.cards or {}) do
                total = total + v.sell_cost
            end
        return {vars = {card.ability.extra.chips, total * card.ability.extra.chipsmod, card.ability.extra.chipsmod}}
    end,

    calculate = function(self, card, context)
        if context.ending_shop and not context.blueprint then
            local total = 0
            for k, v in ipairs(G.jokers and G.jokers.cards or {}) do
                total = total + v.sell_cost
            end
            return {
                func = function()
                    SMODS.scale_card(card, {
                        ref_table = card.ability.extra,
                        ref_value = "chips",
                        scalar_value = "chipsmod",
                        scalar_factor = total,
                        message_colour = G.C.BLUE
                    })
                end
            }
        end
        if context.joker_main and context.cardarea == G.jokers then
            return {
                chips = lenient_bignum(card.ability.extra.chips)
            }
        end
        if context.forcetrigger then
            local total = 0
            for k, v in ipairs(G.jokers and G.jokers.cards or {}) do
                total = total + v.sell_cost
            end
            return {
                SMODS.scale_card(card, {
                    ref_table = card.ability.extra,
                    ref_value = "chips",
                    scalar_value = "chipsmod",
                    scalar_factor = total,
                    message_colour = G.C.BLUE
                }),
                chips = lenient_bignum(card.ability.extra.chips)
            }
        end
    end
}
SMODS.Joker{ --Galvanic Conduit (v56)
    key = "galvanicconduit",
    config = {
        extra = {
            multmod = 5,
            mult = 0
        }
    },
    loc_txt = {
        ['name'] = 'Galvanic Conduit (v56)',
        ['text'] = {
            [1] = 'This Joker gains {C:red}+#1#{} Mult',
            [2] = '{C:attention}this round{} for every',
            [3] = '{C:attention}non-scoring{} cards',
            [4] = 'contained in played hand',
            [5] = '{C:inactive}(Currently{} {C:red}+#2#{} {C:inactive}Mult){}',
        },
        ['unlock'] = {
            [1] = 'Unlocked by default.'
        }
    },
    pos = {
        x = 4,
        y = 14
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
        
        return {vars = {card.ability.extra.multmod, card.ability.extra.mult}}
    end,
    
    calculate = function(self, card, context)
        if context.cardarea == G.jokers and context.joker_main or context.forcetrigger then
            return {
                mult = lenient_bignum(card.ability.extra.mult)
            }
        end
        if context.cardarea == G.jokers and context.before and not context.blueprint then
			local cards = 0
			for k, v in ipairs(context.scoring_hand) do
				v.scoring = true
			end
			for k, v in ipairs(context.full_hand) do
				if not v.scoring then
					cards = cards + 1
					G.E_MANAGER:add_event(Event({
						func = function()
							v:juice_up()
							return true
						end,
					}))
				end
			end
			for k, v in ipairs(context.scoring_hand) do
				v.scoring = nil
			end
            card.ability.extra.mult = lenient_bignum(card.ability.extra.mult) + lenient_bignum(card.ability.extra.multmod * cards)
        end
        if context.end_of_round and context.game_over == false and context.main_eval  and not context.blueprint then
            return {
                func = function()
                    card.ability.extra.mult = 0
                    return true
                end
            }
        end
    end
}

SMODS.Joker{ --Glaive Lord
    key = "glaivelord",
    config = {
        extra = {
            chips = 0,
            chipsmod = 3,
            first = 1
        }
    },
    loc_txt = {
        ['name'] = 'Glaive Lord',
        ['text'] = {
            [1] = 'This Joker gains {C:blue}+#2#{} Chips',
            [2] = 'for each {C:attention}non-first{} scored card',
            [3] = 'of every {C:attention}hand{}{}',
            [4] = '{C:inactive}(Currently {}{C:blue}+#1#{}{C:inactive} Chips){}'
        },
        ['unlock'] = {
            [1] = ''
        }
    },
    pos = {
        x = 2,
        y = 2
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
    soul_pos = {
        x = 3,
        y = 2
    },

    loc_vars = function(self, info_queue, card)
        return {vars = {card.ability.extra.chips, card.ability.extra.chipsmod}}
    end,

    calculate = function(self, card, context)
        if context.individual and context.cardarea == G.play  and not context.blueprint then
            if (card.ability.extra.first or 0) == 1 then
                card.ability.extra.first = 0
            elseif (card.ability.extra.first or 0) ~= 1 then
                return {
                    func = function()
                        SMODS.scale_card(card, {
                            ref_table = card.ability.extra,
                            ref_value = "chips",
                            scalar_value = "chipsmod",
                            message_colour = G.C.BLUE,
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
        if context.after and context.cardarea == G.jokers  and not context.blueprint then
                return {
                    func = function()
                    card.ability.extra.first = 1
                    return true
                end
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

SMODS.Joker{ --Glue Storm (v39+)
    key = "gluestorm",
    config = {
        extra = {
            active = 1, -- 1 = inactive and 0 = active, sholl
        }
    },
    loc_txt = {
        ['name'] = 'Glue Storm (v39+)',
        ['text'] = {
            [1] = 'Retrigger all {C:attention}held in hand{} effects {C:attention}twice{}',
            [2] = 'every other hand {C:inactive}(#1#){}'
        },
        ['unlock'] = {
            [1] = 'Unlocked by default.'
        }
    },
    pos = {
        x = 8,
        y = 8
    },
    display_size = {
        w = 71 * 1, 
        h = 95 * 1
    },
    cost = 4,
    rarity = 2,
    blueprint_compat = true,
    eternal_compat = true,
    perishable_compat = true,
    unlocked = true,
    discovered = true,
    atlas = 'CustomJokers',

    loc_vars = function(self, info_queue, card)
        local function process_var()
			if card.ability.extra.active ~= 0 then -- vrej
				return 'Inactive'
            else
                return 'Active!'
			end
		end
		return {
			vars = {
                process_var(card.ability.extra.active),
			},
		}
    end,

    calculate = function(self, card, context)
        if context.before and context.cardarea == G.jokers and not context.blueprint then
            if to_big((card.ability.extra.active or 0)) == to_big(0) then
                card.ability.extra.active = 1
            elseif to_big((card.ability.extra.active or 0)) ~= to_big(0) then
                card.ability.extra.active = 0
            end
        end
        if context.repetition and context.cardarea == G.hand and (not context.other_card.debuff) and (next(context.card_effects[1]) or #context.card_effects > 1)  then
            if to_big((card.ability.extra.active or 0)) ~= to_big(0) then
                return {
                    repetitions = 2,
                    message = localize('k_again_ex')
                }
            end
        end
    end
}
SMODS.Joker{ --Jugger nut Hole
    key = "juggernuthole",
    config = {
        extra = {
            repetitions = 6
        }
    },
    loc_txt = {
        ['name'] = 'Jugger nut Hole',
        ['text'] = {
            [1] = 'If played hand contains',
            [2] = '{C:attention}Five of a Kind{} or {C:attention}Flush House{},',
            [3] = '{C:attention}Retrigger{} all played cards {C:attention}#1#{} times'
        },
        ['unlock'] = {
            [1] = ''
        }
    },
    pos = {
        x = 9,
        y = 2
    },
    display_size = {
        w = 71 * 1, 
        h = 95 * 1
    },
    cost = 20,
    rarity = 4,
    blueprint_compat = true,
    eternal_compat = true,
    perishable_compat = true,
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
        
        return {vars = {card.ability.extra.repetitions}}
    end,
    
    calculate = function(self, card, context)
        if context.repetition and context.cardarea == G.play  then
            if (next(context.poker_hands["Five of a Kind"]) or next(context.poker_hands["Flush House"])) then
                return {
                    repetitions = lenient_bignum(card.ability.extra.repetitions),
                    message = localize('k_again_ex')
                }
            end
        end
    end
}

SMODS.Joker{ --Pop and Awe
    key = "popandawe",
    config = {
		extra = {
			xchips = 3
		}
    },
    loc_txt = {
        ['name'] = 'Pop and Awe',
        ['text'] = {
            [1] = '{X:blue,C:white}X#1#{} Chips if scoring hand',
            [2] = 'contains {C:attention}3{} or more cards'
        },
        ['unlock'] = {
            [1] = ''
        }
    },
    pos = {
        x = 8,
        y = 3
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
    perishable_compat = true,
    unlocked = true,
    discovered = true,
    atlas = 'CustomJokers',
	
    loc_vars = function(self, info_queue, card)
        
        return {vars = {card.ability.extra.xchips}}
    end,
	
    calculate = function(self, card, context)
        if context.cardarea == G.jokers and context.joker_main then
            if to_big(#context.scoring_hand) >= to_big(3) then
                return {
                    x_chips = lenient_bignum(card.ability.extra.xchips),
                }
            end
        end
        if context.forcetrigger then
            return {
                x_chips = lenient_bignum(card.ability.extra.xchips),
            }
        end
    end
}

SMODS.Joker{ -- Quincy NFT
    key = "quincy_nft",
    config = {
		extra = {
			multiplier = 1.05,
		}
    },
    loc_txt = {
        ['name'] = 'Quincy Action Figure',
        ['text'] = {
            [1] = 'Initial sell value is its cost',
            [2] = 'Increase sell value by {C:attention}#1#x{}',
            [3] = 'when a hand finishes scoring'
        },
        ['unlock'] = {
            [1] = ''
        }
    },
    pos = {
        x = 6,
        y = 16
    },
    display_size = {
        w = 71 * 1, 
        h = 95 * 1
    },
    cost = 8,
    rarity = 1,
    blueprint_compat = false,
    demicoloncompat = true,
    eternal_compat = true,
    perishable_compat = false,
    unlocked = true,
    discovered = true,
    atlas = 'CustomJokers',
	
    loc_vars = function(self, info_queue, card)
        
        return {vars = {card.ability.extra.multiplier}}
    end,

    add_to_deck = function(self, card, context)
        if not from_debuff then
            card.ability.extra_value = (card.ability.extra_value or 0) + 4
            card:set_cost()
        end -- bruh who made extra_value and sell_cost different things -- apparently set_cost fixes that
    end,

    calculate = function(self, card, context)
        if context.forcetrigger or (context.after and not context.blueprint) then
            local total = 0
            for k, v in ipairs(G.jokers and G.jokers.cards or {}) do
                if v == card then
                    total = total + v.sell_cost
                end
            end
            local my_pos = nil
            local check = false
            for i = 1, #G.jokers.cards do
                if G.jokers.cards[i] == card then
                    check = true
                    my_pos = i
                    break
                end
            end
            local target_card = G.jokers.cards[my_pos]
            target_card.ability.extra_value = (card.ability.extra_value or 0) + math.floor(total * (card.ability.extra.multiplier - 1 or 0) * 100 + 0.5) / 100
            target_card:set_cost()
            if check then
            card_eval_status_text(
                card,
                "extra",
                nil,
                nil,
                nil,
                { message = localize('k_upgrade_ex'), colour = G.C.GREEN }
            )
            end
        end
    end
}
SMODS.Joker{ --Riptide Champion (v52)
    key = "ripchamp",
    config = {
        extra = {
            mod = 0.2,
            chips = 1
        }
    },
    loc_txt = {
        ['name'] = 'Riptide Champion (v52)',
        ['text'] = {
            [1] = 'This Joker gains {X:blue,C:white}X#1#{} Chips',
            [2] = 'when each played card is scored',
            [3] = '{C:attention}Resets{} at end of round',
            [4] = '{C:inactive}(Currently{} {X:blue,C:white}X#2#{} {C:inactive}Chips){}'
        },
        ['unlock'] = {
            [1] = 'Unlocked by default.'
        }
    },
    pos = {
        x = 9,
        y = 7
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
        
        return {vars = {card.ability.extra.mod, card.ability.extra.chips}}
    end,
    
    calculate = function(self, card, context)
        if context.individual and context.cardarea == G.play  and not context.blueprint then
            return {
                func = function()
                    SMODS.scale_card(card, {
                        ref_table = card.ability.extra,
                        ref_value = "chips",
                        scalar_value = "mod",
                        message_colour = G.C.BLUE
                    })
                end
            }
        end
        if context.cardarea == G.jokers and context.joker_main  then
            return {
                x_chips = lenient_bignum(card.ability.extra.chips)
            }
        end
        if context.end_of_round and context.game_over == false and context.main_eval  and not context.blueprint then
            return {
                func = function()
                    card.ability.extra.chips = 1
                    return true
                end,
                message = localize("k_reset")
            }
        end
        if context.forcetrigger then
			return {
                func = function()
                    SMODS.scale_card(card, {
                        ref_table = card.ability.extra,
                        ref_value = "chips",
                        scalar_value = "mod",
                        no_message = true
                    })
                end,
				Xchip_mod = lenient_bignum(card.ability.extra.chips),
			}
        end
    end
}
SMODS.Joker{ --Super Brittle (v51)
    key = "sbrit",
    config = {
        extra = {
            chips = 100
        }
    },
    loc_txt = {
        ['name'] = 'Super Brittle (v51)',
        ['text'] = {
            [1] = 'Each held in hand {C:attention}5s{}',
            [2] = 'give {C:blue}+#1#{} Chips'
        },
        ['unlock'] = {
            [1] = 'Unlocked by default.'
        }
    },
    pos = {
        x = 7,
        y = 8
    },
    display_size = {
        w = 71 * 1, 
        h = 95 * 1
    },
    cost = 5,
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
        if context.individual and context.cardarea == G.hand and not context.end_of_round  then
            if context.other_card:get_id() == 5 then
                return {
                    chips = lenient_bignum(card.ability.extra.chips)
                }
            end
        end
        if context.forcetrigger then
            return {
                chips = lenient_bignum(card.ability.extra.chips)
            }
        end
    end
}
SMODS.Joker{ --:squalch:
    key = "squalch",
    config = {
        extra = {
            chips = 4,
        }
    },
    loc_txt = {
        ['name'] = ':squalch:',
        ['text'] = {
            [1] = '{C:blue}+#2#{} Chips',
            [2] = '{C:attention}Quadratically{} increases',
            [3] = 'if first played hand has',
            [4] = 'exactly {C:attention}4{} {C:spectral}scoring{} cards',
            [5] = '{C:inactive,s:0.7}(ex. +16, +25, +36, +49...){}'
        },
        ['unlock'] = {
            [1] = ''
        }
    },
    pos = {
        x = 0,
        y = 0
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
        return {vars = {card.ability.extra.chips, card.ability.extra.chips ^ 2}}
    end,

    calculate = function(self, card, context)
        if context.before and context.cardarea == G.jokers  then
            if (#context.scoring_hand == 4 and G.GAME.current_round.hands_played == 0) then
                card.ability.extra.chips = card.ability.extra.chips + 1
                return {
                    message = localize('k_upgrade_ex')
                }
            end
        end
        if context.cardarea == G.jokers and context.joker_main then
            return {
                chips = lenient_bignum(card.ability.extra.chips ^ 2)
            }
        end
        if context.forcetrigger then
            card.ability.extra.chips = card.ability.extra.chips + 1
            return {
                chips = lenient_bignum(card.ability.extra.chips ^ 2)
            }
        end
    end
}

SMODS.Joker{ --Tricky tracks
    key = "trickytracks",
    config = {
        extra = {
            mult = 1
        }
    },
    loc_txt = {
        ['name'] = 'Tricky tracks',
        ['text'] = {
            [1] = '{X:red,C:white}XMult{} increases once if',
            [2] = 'played hand is {C:attention}Three of a Kind{}',
            [3] = '{X:red,C:white}XMult{} scales faster the further',
            [4] = 'it is away from {X:red,C:white}X3{} Mult',
            [5] = '{C:inactive}(Currently {}{X:red,C:white}X#1#{}{C:inactive} Mult, increases by{} {X:red,C:white}#2#{}{C:inactive}){}'
        },
        ['unlock'] = {
            [1] = 'Unlocked by default.'
        }
    },
    pos = {
        x = 7,
        y = 6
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
        local scale = lenient_bignum(math.abs(3 - card.ability.extra.mult) * 0.1 + 0.1)
        return {vars = {card.ability.extra.mult, scale}}
    end,
    
    calculate = function(self, card, context)
        local scale = lenient_bignum(math.abs(3 - card.ability.extra.mult) * 0.1 + 0.1)
        if context.before and context.cardarea == G.jokers  and not context.blueprint then
            if context.scoring_name == "Three of a Kind" then
                if to_big then
                    card.ability.extra.mult = to_big(card.ability.extra.mult) + to_big(scale)
                else
                    card.ability.extra.mult = card.ability.extra.mult + scale
                end
                return {
                    message = localize('k_upgrade_ex')
                }
            end
        end
        if context.cardarea == G.jokers and context.joker_main  then
            return {
                Xmult = lenient_bignum(card.ability.extra.mult)
            }
        end
        if context.forcetrigger then
            if to_big then
                card.ability.extra.mult = to_big(card.ability.extra.mult) + to_big(scale)
            else
                card.ability.extra.mult = card.ability.extra.mult + scale
            end
            return {
                Xmult = lenient_bignum(card.ability.extra.mult)
                }
        end
    end
}


SMODS.Joker{ --Water Tower
    key = "watertower",
    config = {
        extra = {
            mult = 0,
            multmod = 2
        }
    },
    loc_txt = {
        ['name'] = 'Water Tower',
        ['text'] = {
            [1] = 'This Joker gains {C:red}+#2#{} Mult if',
            [2] = 'played hand is not your',
            [3] = '{C:attention}most played{} Poker Hand',
            [4] = '{C:inactive}(Currently{} {C:red}+#1#{} {C:inactive}Mult){}'
        },
        ['unlock'] = {
            [1] = ''
        }
    },
    pos = {
        x = 0,
        y = 5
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
        
        return {vars = {card.ability.extra.mult, card.ability.extra.multmod}}
    end,
    
    calculate = function(self, card, context)
        if context.before and context.cardarea == G.jokers  and not context.blueprint then
            if (function()
                local current_played = G.GAME.hands[context.scoring_name].played or 0
                for handname, values in pairs(G.GAME.hands) do
                    if handname ~= context.scoring_name and values.played >= current_played and values.visible then
                        return true
                    end
                end
                return false
            end)() then
                return {
                    func = function()
                        SMODS.scale_card(card, {
                            ref_table = card.ability.extra,
                            ref_value = "mult",
                            scalar_value = "multmod",
                            message_colour = G.C.RED
                        })
                    end
                }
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
                        scalar_value = "multmod",
                        no_message = true
                    })
                end,
                mult = lenient_bignum(card.ability.extra.mult)
            }
        end
    end
}
if Cryptid then --Cryptlib
SMODS.Joker{ --tt5
    key = "tt5bug",
    config = {
        extra = {
        }
    },
    loc_txt = {
        ['name'] = 'Total transformation bug (v38)',
        ['text'] = {
            [1] = '{C:attention}Force-trigger{} Joker to the {C:attention}right{}',
            [2] = 'when Joker to the {C:attention}left{} is triggered',
        },
        ['unlock'] = {
            [1] = 'Unlocked by default.'
        }
    },
    pos = {
        x = 4,
        y = 7
    },
    display_size = {
        w = 71 * 1, 
        h = 95 * 1
    },
    cost = 20,
    rarity = 4,
    blueprint_compat = false,
    eternal_compat = true,
    perishable_compat = true,
    unlocked = true,
    discovered = true,
    atlas = 'CustomJokers',
	soul_pos = { x = 5, y = 7, extra = { x = 6, y = 7 } },
    
    calculate = function(self, card, context)
        if context.post_trigger then
            local left_joker = nil
            for k, v in ipairs(G.jokers.cards) do
                if v == card then
                    if k > 1 then
                        left_joker = G.jokers.cards[k - 1]
                    end
                end
            end
            if left_joker and context.other_card == left_joker then
			    for i = 1, #G.jokers.cards do
				    if G.jokers.cards[i] == card and G.jokers.cards[i + 1] then
						local results = Cryptid.forcetrigger(G.jokers.cards[i + 1], context) or Spectrallib.get_forcetrigger_results(G.jokers.cards[i + 1], context)
						if results and results.jokers then
							return results.jokers
						end
					end
				end
			end
        end
    end
}
end

if Talisman then
	
SMODS.Joker{ --Overclock
    key = "overclock",
    config = {
        extra = {
            odds = 3
        }
    },
    loc_txt = {
        ['name'] = 'Overclock',
        ['text'] = {
            [1] = 'Other held {C:attention}Joker{} each has',
            [2] = '{C:green}#1# in #2#{} chance to retrigger',
            [3] = 'All income is increased by {X:gold,C:white}67%{}'
        },
        ['unlock'] = {
            [1] = ''
        }
    },
    pos = {
        x = 5,
        y = 3
    },
    display_size = {
        w = 71 * 1, 
        h = 95 * 1
    },
    cost = 30,
    rarity = "sholium_peculiar",
    blueprint_compat = true,
    eternal_compat = true,
    perishable_compat = false,
    unlocked = true,
    discovered = true,
    atlas = 'CustomJokers',
    in_pool = function(self, args)
          return (
          not args 
          or args.source ~= 'buf' and args.source ~= 'jud' and args.source ~= 'rif' and args.source ~= 'rta' and args.source ~= 'sou' and args.source ~= 'uta' and args.source ~= 'wra' 
          or args.source == 'sho'
          )
          and true
      end,

    loc_vars = function(self, info_queue, card)
        local new_numerator, new_denominator = SMODS.get_probability_vars(card, 2, card.ability.extra.odds, 'j_sholium_overclock') 
        return {vars = {new_numerator, new_denominator}}
    end,

    calculate = function(self, card, context)
		if context.retrigger_joker_check and not context.retrigger_joker and context.other_card ~= self and context.other_card.config.center.key:sub(-6) ~= 'catowl' then -- vrej
            if SMODS.pseudorandom_probability(card, 'group_0_86561525', 2, card.ability.extra.odds, 'j_sholium_overclock', false) then
                return {
                    message = localize("k_again_ex"),
                    repetitions = 1,
                    card = card,
                }
            end
		end
    end
}

local oldeasedollars = ease_dollars

function ease_dollars(mod, instant)
    if to_big(mod) > to_big(0) then
        local mult = 1

        for _, card in ipairs(SMODS.find_card("j_sholium_overclock")) do
            mult = mult * 1.67
        end

        return oldeasedollars(mod * mult, instant)
    end

    return oldeasedollars(mod, instant)
end -- stolen from ascensio

end
