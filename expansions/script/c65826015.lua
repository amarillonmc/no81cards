--暗黑球衍生物
--①：1回合1次适用，给这张卡放置1个暗黑球指示物。
--②：这张卡的攻击力·守备力上升这张卡放置的暗黑球指示物数量×1000。
--③：这张卡从场上离开时适用，可以选最多有这张卡放置的暗黑球指示物数量的场上·墓地的卡里侧表示除外。
local s,id,o=GetID()
local COUNTER=0xa32
--指示物数量镜像：离场时指示物会被清空，这里记一份备用
local cnt={}
--① 「这张卡放指示物」已适用过的回合（每张衍生物各自 1 次）
local placed={}
function s.initial_effect(c)
	--特殊指示物必须先在卡上许可，否则 Card.AddCounter 直接返回 false
	c:EnableCounterPermit(COUNTER,LOCATION_ONFIELD)
	--① 结束阶段时：放1个暗黑球指示物（每张各1次，不开连锁）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e1:SetCode(EVENT_ADJUST)
	e1:SetRange(LOCATION_ONFIELD)
	e1:SetCountLimit(1)
	e1:SetCondition(s.cncon)
	e1:SetOperation(s.cntop)
	c:RegisterEffect(e1)
	--② 攻击力·守备力上升指示物数量×1000
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_UPDATE_ATTACK)
	e2:SetValue(s.upval)
	c:RegisterEffect(e2)
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE)
	e3:SetCode(EFFECT_UPDATE_DEFENSE)
	e3:SetValue(s.upval)
	c:RegisterEffect(e3)
	--记录指示物数量
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e4:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e4:SetCode(EVENT_ADD_COUNTER)
	e4:SetOperation(s.recop)
	c:RegisterEffect(e4)
	--③ 离开场上时适用：可以选最多指示物数量的场上·墓地的卡里侧除外（选0张即不适用，不开连锁）
	s.reg_leave(c)
	s.cap_rule(c)
end
function s.cncon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c or not c:IsFaceup() or not c:IsCanAddCounter(COUNTER,1) then return false end
	--1回合1次（每张衍生物各自计数）
	return placed[c:GetFieldID()]~=Duel.GetTurnCount()
end
function s.cntop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c then return end
	placed[c:GetFieldID()]=Duel.GetTurnCount()
	c:AddCounter(COUNTER,1)
end
function s.upval(e,c)
	return c:GetCounter(COUNTER)*1000
end
function s.recop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	cnt[c:GetFieldID()]=c:GetCounter(COUNTER)
end
function s.counterof(c)
	local n=cnt[c:GetFieldID()]
	if n==nil then n=c:GetCounter(COUNTER) end
	return n or 0
end
function s.rmfilter(c)
	return c:IsAbleToRemove()
end
--③ 本体：给「双重释放」这类外部效果复用时也从这里取
function s.leave_apply(tp,pc)
	if not pc then return end
	local n=s.counterof(pc)
	local g=Duel.GetMatchingGroup(s.rmfilter,tp,LOCATION_ONFIELD+LOCATION_GRAVE,LOCATION_ONFIELD+LOCATION_GRAVE,nil)
	if g:GetCount()==0 or n<=0 then return end
	Duel.Hint(HINT_CARD,0,id)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
	local sg=g:Select(tp,0,math.min(n,g:GetCount()),nil)
	if sg:GetCount()>0 then
		Duel.HintSelection(sg)
		Duel.Remove(sg,POS_FACEDOWN,REASON_EFFECT)
	end
end
--③ 全局监听：衍生物自己身上的效果在离场前会被 reset（ocgcore 的衍生物离场分支），
--所以用不带 handler 的全局效果在事件里筛「原本在场上、卡号是本衍生物」的卡。
--离场事件里只记账，等紧接着的 ADJUST（不开连锁）再统一处理：事件处理里直接选卡/除外会被判成递归事件
function s.reg_leave(c)
	_G.BLUEFISH_LEAVE_WATCH=_G.BLUEFISH_LEAVE_WATCH or {}
	_G.BLUEFISH_LEAVE_WATCH[id]=true
	if _G.BLUEFISH_LEAVE_WATCH.registered then return end
	_G.BLUEFISH_LEAVE_WATCH.registered=true
	_G.BLUEFISH_PENDING=_G.BLUEFISH_PENDING or {}
	local gw=Effect.GlobalEffect()
	gw:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	gw:SetCode(EVENT_LEAVE_FIELD)
	gw:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	gw:SetOperation(s.leavewatch)
	Duel.RegisterEffect(gw,0)
	local gp=Effect.GlobalEffect()
	gp:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	gp:SetCode(EVENT_ADJUST)
	gp:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	gp:SetOperation(s.pendop)
	Duel.RegisterEffect(gp,0)
end
function s.leavewatch(e,tp,eg,ep,ev,re,r,rp)
	if not eg then return end
	for tc in aux.Next(eg) do
		if tc:IsPreviousLocation(LOCATION_ONFIELD) and _G.BLUEFISH_LEAVE and _G.BLUEFISH_LEAVE[tc:GetCode()] then
			_G.BLUEFISH_PENDING[#_G.BLUEFISH_PENDING+1]={code=tc:GetCode(),tp=tc:GetPreviousControler(),card=tc}
		end
	end
end
function s.pendop(e,tp,eg,ep,ev,re,r,rp)
	if not _G.BLUEFISH_PENDING or _G.BLUEFISH_DRAINING or #_G.BLUEFISH_PENDING==0 then return end
	--这里的选卡/选位置/特殊召唤会 yield；期间内核执行别的处理时可能再次触发 EVENT_ADJUST，
	--若又调用同一个效果就会报「recursive event trigger detected」。所以先把当前监听效果摘掉，
	--再挂一个新的同款监听（新 effect 的 operation 引用不同）；真正重入时 _G.BLUEFISH_DRAINING 为真直接返回
	e:Reset()
	local ne=Effect.GlobalEffect()
	ne:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	ne:SetCode(EVENT_ADJUST)
	ne:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	ne:SetOperation(s.pendop)
	Duel.RegisterEffect(ne,0)
	_G.BLUEFISH_DRAINING=true
	while #_G.BLUEFISH_PENDING>0 do
		local item=_G.BLUEFISH_PENDING[1]
		table.remove(_G.BLUEFISH_PENDING,1)
		local mod=_G.BLUEFISH_LEAVE[item.code]
		if mod and mod.leave_apply then
			mod.leave_apply(item.tp,item.card)
		end
	end
	_G.BLUEFISH_DRAINING=false
end
--衍生物数量上限规则（见卡面 # 注释）
function s.cap_rule(c)
	if Duel.GetFlagEffect(0,65826098)~=0 then return end
	Duel.RegisterFlagEffect(0,65826098,RESET_EVENT+RESETS_STANDARD,0,1)
	local e=Effect.CreateEffect(c)
	e:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e:SetCode(EVENT_ADJUST)
	e:SetOperation(s.capop)
	Duel.RegisterEffect(e,0)
end
function s.capfilter(c,tp)
	return c:GetControler()==tp and (c:IsCode(65826000) or c:IsCode(65826005) or c:IsCode(65826010)
		or c:IsCode(65826015) or c:IsCode(65826020))
end
function s.capop(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetFlagEffect(0,65826097)~=0 then return end
	Duel.RegisterFlagEffect(0,65826097,0,0,1)
	for p=0,1 do
		--上限：基础3 +「扩容」每张+2 -「暴涨」每张-1（暂定无上下限，最低0）
		local cap=3+2*#({Duel.IsPlayerAffectedByEffect(p,65826040)})-#({Duel.IsPlayerAffectedByEffect(p,65826075)})
		if cap<0 then cap=0 end
		local g=Duel.GetMatchingGroup(s.capfilter,p,LOCATION_ONFIELD,LOCATION_ONFIELD,nil,p)
		local n=g:GetCount()
		if n>cap then
			local list={}
			for tc in aux.Next(g) do list[#list+1]=tc end
			table.sort(list,function(a,b) return a:GetFieldID()<b:GetFieldID() end)
			for i=1,n-cap do
				Duel.SendtoGrave(list[i],REASON_RULE)
			end
		end
	end
	Duel.ResetFlagEffect(0,65826097)
end

--「双重释放」要额外重复1次离场效果时从这里取本体
_G.BLUEFISH_LEAVE=_G.BLUEFISH_LEAVE or {}
_G.BLUEFISH_LEAVE[id]=s
