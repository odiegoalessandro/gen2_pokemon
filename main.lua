local function loadModule(mod, path)
    local source, readError = mod:read(path)

    assert(
        source,
        "Error reading "
            .. path
            .. ": "
            .. tostring(readError)
    )

    local chunk, loadError = load(
        source,
        "@" .. path
    )

    assert(
        chunk,
        "Error loading "
            .. path
            .. ": "
            .. tostring(loadError)
    )

    return chunk()
end


local function ensureMove(
    mod,
    gold,
    MoveConverter,
    moveId
)
    local existing =
        mod.content.moves:get(moveId)

    if existing then
        return true
    end

    local sourceMove =
        gold.content.moves:get(moveId)

    if not sourceMove then
        mod.log:error(
            "Move not found in Gold: "
            .. tostring(moveId)
        )

        return false
    end

    local convertedMove, convertError =
        MoveConverter.convert(sourceMove)

    if not convertedMove then
        mod.log:warn(
            "Gen 2 move not supported yet: "
            .. moveId
            .. " ("
            .. tostring(convertError)
            .. ")"
        )

        return false
    end

    mod.content.moves:register(
        convertedMove.id,
        convertedMove
    )

    return true
end


local function filterUnsupportedMoves(
    mod,
    pokemon
)
    local level1Moves = {}
    local learnset = {}

    for _, moveId
        in ipairs(pokemon.level1Moves or {}) do

        if mod.content.moves:get(moveId) then
            table.insert(
                level1Moves,
                moveId
            )
        else
            mod.log:warn(
                pokemon.id
                .. ": removing unsupported move: "
                .. moveId
            )
        end
    end

    for _, entry
        in ipairs(pokemon.learnset or {}) do

        if mod.content.moves:get(entry.move) then
            table.insert(
                learnset,
                entry
            )
        else
            mod.log:warn(
                pokemon.id
                .. ": removing unsupported move: "
                .. entry.move
            )
        end
    end

    pokemon.level1Moves =
        level1Moves

    pokemon.learnset =
        learnset
end


local function ensurePokemon(
    mod,
    gold,
    PokemonConverter,
    MoveConverter,
    speciesId,
    visiting
)
    visiting =
        visiting or {}

    local existing =
        mod.content.pokemon:get(speciesId)

    if existing then
        return existing
    end

    if visiting[speciesId] then
        error(
            "Circular Pokemon dependency: "
            .. speciesId
        )
    end

    visiting[speciesId] =
        true

    local source =
        gold.content.pokemon:get(speciesId)

    if not source then
        error(
            "Pokemon not found in Gold: "
            .. speciesId
        )
    end

    for _, entry
        in ipairs(source.levelMoves or {}) do

        ensureMove(
            mod,
            gold,
            MoveConverter,
            entry.move
        )
    end

    for _, evolution
        in ipairs(source.evolutions or {}) do

        if evolution.into then
            ensurePokemon(
                mod,
                gold,
                PokemonConverter,
                MoveConverter,
                evolution.into,
                visiting
            )
        end
    end

    local converted =
        PokemonConverter.convert(
            gold,
            source
        )

    filterUnsupportedMoves(
        mod,
        converted
    )

    mod.content.pokemon:register(
        converted.id,
        converted
    )

    visiting[speciesId] =
        nil

    return converted
end


return function(mod)
    local PokemonConverter =
        loadModule(
            mod,
            "src/pokemon_converter.lua"
        )

    local MoveConverter =
        loadModule(
            mod,
            "src/move_converter.lua"
        )

    local gold, reason =
        mod.datasets:open("gold")

    if not gold then
        mod.log:warn(
            "Pokemon Gold is not available: "
            .. tostring(reason)
        )

        return
    end

    ensurePokemon(
        mod,
        gold,
        PokemonConverter,
        MoveConverter,
        "CHIKORITA"
    )

    mod.content.constants:patch(
        "dexSize",
        154
    )

    mod.events:on(
        "pokemon.before_give",
        function(gift)
            local map =
                gift.ctx.overworld
                and gift.ctx.overworld.map

            if not map
                or map.id ~= "OAKS_LAB" then
                return
            end

            local starters = {
                BULBASAUR = true,
                CHARMANDER = true,
                SQUIRTLE = true,
            }

            if starters[gift.species] then
                gift.species =
                    "CHIKORITA"

                gift.level =
                    5
            end
        end
    )

    mod.log:info(
        "CHIKORITA family registered"
    )
end