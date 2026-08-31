local PokemonConverter = {}

local function convertStats(source)
    -- return {
    --     hp = source.baseStats.hp,
    --     attack = source.baseStats.attack,
    --     defense = source.baseStats.defense,
    --     speed = source.baseStats.speed,
    --     special = source.baseStats.specialAttack,
    -- }
    return {
        hp = 255,
        attack = 255,
        defense = 255,
        speed = 255,
        special = 255,
    }
end

local function convertEvolutionMethod(source)
    if source.method == "EVOLVE_LEVEL" then
        return {
            method = "LEVEL",
            level = source.level,
        }

    elseif source.method == "EVOLVE_ITEM" then
        return {
            method = "ITEM",
            item = source.item,
        }

    elseif source.method == "EVOLVE_TRADE" then
        return {
            method = "TRADE",
        }

    else
        error(
            "Unknown evolution method: "
            .. tostring(source.method)
        )
    end
end


local function convertEvolutions(source)
    local evolutions = {}

    for _, evolution in ipairs(source.evolutions or {}) do
        local converted =
            convertEvolutionMethod(evolution)

        converted.species = evolution.into

        table.insert(
            evolutions,
            converted
        )
    end

    return evolutions
end

local function convertGrowthRate(source)
    if source.growthRate == "GROWTH_MEDIUM_SLOW" then
        return "MEDIUM_SLOW"
    end

    error(
        "Unknown growth rate: "
        .. tostring(source.growthRate)
    )
end

local function convertLevelMoves(source)
    local level1Moves = {}
    local learnset = {}

    for _, entry in ipairs(source.levelMoves or {}) do
        if entry.level == 1 then
            table.insert(
                level1Moves,
                entry.move
            )
        else
            table.insert(
                learnset,
                {
                    level = entry.level,
                    move = entry.move,
                }
            )
        end
    end

    return level1Moves, learnset
end

function PokemonConverter.convert(gold, source)
    local  level1MovesConverted, learnsetConverted = convertLevelMoves(source)
    
    return {
        id = source.name:upper(),
        name = source.name:upper(),
        dex = source.dex,
        types = source.types,

        baseStats = convertStats(source),

        catchRate = source.catchRate,
        baseExp = source.baseExp,
        growthRate = convertGrowthRate(source),

        level1Moves = level1MovesConverted,
        learnset = learnsetConverted,
        evolutions = convertEvolutions(source),

        spriteFront = gold.assets:path(source.spriteFront),
        spriteBack = gold.assets:path(source.spriteBack),

        frontSize = source.picSize,

        -- Fix the battle scale
        battleScaleFront = 1,
        battleScaleBack = 1,
    }
end

return PokemonConverter