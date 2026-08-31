local MoveConverter = {}


local function convertEffect(source)
    if source.effect == "EFFECT_SYNTHESIS" then
        return "HEAL_EFFECT"
    end

    return nil,
        "Unsupported Gen 2 move effect: "
        .. tostring(source.effect)
end


function MoveConverter.convert(source)
    local effect, effectError =
        convertEffect(source)

    if not effect then
        return nil, effectError
    end

    return {
        id = source.id,
        name = source.name,
        type = source.type,
        power = source.power,
        accuracy = source.accuracy,
        pp = source.pp,
        effect = effect,
    }
end


return MoveConverter