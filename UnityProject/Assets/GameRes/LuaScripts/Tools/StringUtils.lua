function Split(str, reps)
    local resultStrList = {}
    string.gsub(str,'[^'..reps..']+',function (w)
        table.insert(resultStrList,w)
    end)
    return resultStrList
end

function IsNilOrEmpty(str)
    return str == nil or str == ""
end