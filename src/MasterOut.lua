local function GetNumbersOnlyInput(name, value, maxTextLength)
    if value == nil then
        return nil
    end

    return {
        name = name,
        value = value,
        whiteFilter = "0123456789",
        vkPlugin = "NumericInput",
        maxTextLength = maxTextLength or 4
    }
end
-------------

function Execute(command)
    Cmd(command)
end
function CreateMasterSequence(selected, amount)

    Execute("Clearall")
    Execute("Store Sequence " .. selected.no - 1)
    local master= GetObject("Sequence " .. selected.no - 1)
    master:Set("Name", selected.name .. " - Master")
    amount = amount + 1
    for i = 1, amount do
        Execute("Store Sequence " .. selected.no + -1 .. " Cue " .. i)
        local cue = master[2 + i][1]
        cue:Set("Command", "Top #[Sequence " .. selected.no + i - 1 .. "]")
    end
end
function CreateSubSequences(selected, amount, groups)
    local function SetXAndGroupsForSequence(sequence, x)
        local cues = sequence:Children()

        for c = 1, #cues do
            local parts = cues[c]:Children()
            for p = 1, #parts do
                local recipes = parts[p]
                for r = 1, #recipes do
                    local recipe = recipes[r]
                    recipe:Set("X", x)
                    recipe:Set("XGroup", groups)
                end
            end
        end
    end

    SetXAndGroupsForSequence(selected, 1)
    for i = 1, amount do
        Execute("Copy Sequence " .. selected.no .. " at " .. selected.no + i)
        local newSequence = GetObject("Sequence " .. selected.no + i)
        SetXAndGroupsForSequence(newSequence, i + 1)
    end
end

function BuildUI()

    local result = MessageBox({
        title = "MasterOut",
        inputs = {
            GetNumbersOnlyInput("Groups Of", "");
            GetNumbersOnlyInput("Amount", "")
        },
        commands = {
            {
                name = "Cancel",
                value = 2
            },
            {
                name = "Create!",
                value = 1
            },
        }
    })

    local ins = result.inputs
    if result.result == 1 then
       return math.tointeger(ins["Groups Of"]), math.tointeger(ins["Amount"])
    end

    return nil
end

function main()
    if SelectedSequence() == nil then
        Confirm("Error", "No sequence selected!")
        return
    end

    local groups, amount = BuildUI()

    if amount == nil then
        return
    end

    if #ObjectList("Sequence " .. SelectedSequence().no - 1 .. " Thru " .. SelectedSequence().no + amount) > 1 then
        Confirm("Error", "There are Sequences in the way!")
        return
    end

    groups = groups or amount + 1
    local selected = SelectedSequence()
    CreateSubSequences(selected, amount, groups)
    CreateMasterSequence(selected, amount)
end

return main;