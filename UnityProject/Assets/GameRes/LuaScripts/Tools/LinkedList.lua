--双向链表。
--
--适合「频繁在中间插入/删除、且遍历时可能删自己」的场景（buff 列表、定时器、对象池队列等）。
--table.remove 是 O(n) 并且遍历中删除会漏项，链表这两点都是 O(1) 且安全。
--
--用法：
--  local LinkedList = require("Tools.LinkedList")
--  local list = LinkedList()
--  local node = list:PushBack(value)        -- 返回 node，拿着它可以 O(1) 删除
--  list:PushFront(value)
--  list:InsertAfter(node, value) / list:InsertBefore(node, value)
--  list:Remove(node)                        -- 删除指定节点，重复删除是安全的
--  list:RemoveValue(value)                  -- 删除第一个 value 相等的节点
--  list:PopFront() / list:PopBack()         -- 返回 value
--  list:Front() / list:Back()               -- 返回 value，空表返回 nil
--  list:FrontNode() / list:BackNode()       -- 返回 node
--  list:Find(value) / list:FindIf(pred)     -- 返回 node
--  list:Count() / list:IsEmpty() / list:Clear()
--  for node, value in list:Iter() do ... end          -- 正向遍历，遍历中可以 list:Remove(node)
--  for node, value in list:ReverseIter() do ... end   -- 反向遍历，同样允许删当前节点
--  list:ForEach(function(value, node) ... end)        -- 回调返回 true 可提前结束
--  list:ToTable()                                      -- 拷贝成数组
--
--node 的字段：node.value 可以直接读写；node.prev / node.next 只读；node.list 指向所属链表，
--节点被移除后 node.list 为 nil，可用 list:Contains(node) 判断。
--注意：value 可以是任意非 nil 的值（包括 false）。

local ctor = function(self)
    --哨兵节点：head.next 是第一个元素，head.prev 是最后一个元素。空表时 head.next == head.prev == head。
    --用哨兵省掉所有「头/尾是否为 nil」的分支。
    local head = {}
    head.next = head
    head.prev = head
    self._head = head
    self._count = 0
end

local LinkedList = Class(ctor)

--------------------------------------------------------------------------------
-- 内部
--------------------------------------------------------------------------------

--把 node 插到 pos 之前
local function LinkBefore(self, pos, node)
    local prev = pos.prev
    node.prev = prev
    node.next = pos
    prev.next = node
    pos.prev = node
    node.list = self
    self._count = self._count + 1
    return node
end

local function NewNode(value)
    if value == nil then
        error("LinkedList: value can not be nil")
    end
    return { value = value }
end

local function CheckNode(self, node)
    if node == nil or node.list ~= self then
        error("LinkedList: node does not belong to this list")
    end
end

--------------------------------------------------------------------------------
-- 增
--------------------------------------------------------------------------------

function LinkedList:PushBack(value)
    return LinkBefore(self, self._head, NewNode(value))
end

function LinkedList:PushFront(value)
    return LinkBefore(self, self._head.next, NewNode(value))
end

function LinkedList:InsertBefore(node, value)
    CheckNode(self, node)
    return LinkBefore(self, node, NewNode(value))
end

function LinkedList:InsertAfter(node, value)
    CheckNode(self, node)
    return LinkBefore(self, node.next, NewNode(value))
end

--------------------------------------------------------------------------------
-- 删
--------------------------------------------------------------------------------

--移除节点，返回其 value。节点不在本链表里（已被移除过）时什么都不做并返回 nil。
--被移除的节点保留 prev/next 指针不清空，这样遍历中删当前节点后迭代器仍能找到下一个。
function LinkedList:Remove(node)
    if node == nil or node.list ~= self then
        return nil
    end
    node.prev.next = node.next
    node.next.prev = node.prev
    node.list = nil
    self._count = self._count - 1
    return node.value
end

--删除第一个 value 相等的节点，返回是否删到了
function LinkedList:RemoveValue(value)
    local node = self:Find(value)
    if node == nil then
        return false
    end
    self:Remove(node)
    return true
end

--删除所有满足 pred(value, node) 的节点，返回删除个数
function LinkedList:RemoveIf(pred)
    local removed = 0
    local head = self._head
    local node = head.next
    while node ~= head do
        local nextNode = node.next
        if pred(node.value, node) then
            self:Remove(node)
            removed = removed + 1
        end
        node = nextNode
    end
    return removed
end

function LinkedList:PopFront()
    local head = self._head
    if head.next == head then
        return nil
    end
    return self:Remove(head.next)
end

function LinkedList:PopBack()
    local head = self._head
    if head.prev == head then
        return nil
    end
    return self:Remove(head.prev)
end

function LinkedList:Clear()
    local head = self._head
    local node = head.next
    while node ~= head do
        local nextNode = node.next
        node.list = nil
        node.prev = nil
        node.next = nil
        node = nextNode
    end
    head.next = head
    head.prev = head
    self._count = 0
end

--------------------------------------------------------------------------------
-- 查
--------------------------------------------------------------------------------

function LinkedList:Count()
    return self._count
end

function LinkedList:IsEmpty()
    return self._count == 0
end

function LinkedList:Contains(node)
    return node ~= nil and node.list == self
end

function LinkedList:FrontNode()
    local head = self._head
    if head.next == head then
        return nil
    end
    return head.next
end

function LinkedList:BackNode()
    local head = self._head
    if head.prev == head then
        return nil
    end
    return head.prev
end

function LinkedList:Front()
    local node = self:FrontNode()
    return node and node.value
end

function LinkedList:Back()
    local node = self:BackNode()
    return node and node.value
end

--node 的下一个 / 上一个节点，到头返回 nil（跳过哨兵）
function LinkedList:NextNode(node)
    local n = node.next
    if n == nil or n == self._head then
        return nil
    end
    return n
end

function LinkedList:PrevNode(node)
    local p = node.prev
    if p == nil or p == self._head then
        return nil
    end
    return p
end

function LinkedList:Find(value)
    local head = self._head
    local node = head.next
    while node ~= head do
        if node.value == value then
            return node
        end
        node = node.next
    end
    return nil
end

--pred(value, node) 返回 true 时命中
function LinkedList:FindIf(pred)
    local head = self._head
    local node = head.next
    while node ~= head do
        if pred(node.value, node) then
            return node
        end
        node = node.next
    end
    return nil
end

--------------------------------------------------------------------------------
-- 遍历
--------------------------------------------------------------------------------

--for node, value in list:Iter() do ... end
--迭代器在返回当前节点前已经记住了下一个节点，所以循环体里 Remove(node) 是安全的。
--但不要在循环体里删「下一个」节点，那样会访问到已移除的节点。
function LinkedList:Iter()
    local head = self._head
    local nextNode = head.next
    return function()
        local node = nextNode
        if node == head then
            return nil
        end
        nextNode = node.next
        return node, node.value
    end
end

function LinkedList:ReverseIter()
    local head = self._head
    local prevNode = head.prev
    return function()
        local node = prevNode
        if node == head then
            return nil
        end
        prevNode = node.prev
        return node, node.value
    end
end

--fn(value, node) 返回 true 则停止遍历，并把该 node 返回
function LinkedList:ForEach(fn)
    for node, value in self:Iter() do
        if fn(value, node) == true then
            return node
        end
    end
    return nil
end

--拷贝成数组 {value1, value2, ...}
function LinkedList:ToTable()
    local result = {}
    local i = 0
    for _, value in self:Iter() do
        i = i + 1
        result[i] = value
    end
    return result
end

--从数组批量追加到尾部
function LinkedList:PushBackRange(array)
    for i = 1, #array do
        self:PushBack(array[i])
    end
end

--把 node 移到链表头/尾（LRU 之类的场景用），O(1)
function LinkedList:MoveToFront(node)
    CheckNode(self, node)
    if self._head.next == node then
        return
    end
    self:Remove(node)
    LinkBefore(self, self._head.next, node)
end

function LinkedList:MoveToBack(node)
    CheckNode(self, node)
    if self._head.prev == node then
        return
    end
    self:Remove(node)
    LinkBefore(self, self._head, node)
end

function LinkedList:ToString(valueToString)
    valueToString = valueToString or tostring
    local parts = {}
    for _, value in self:Iter() do
        parts[#parts + 1] = valueToString(value)
    end
    return "[" .. table.concat(parts, ", ") .. "]"
end

return LinkedList
