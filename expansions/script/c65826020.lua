--玻璃球衍生物
--①：自己·对方的结束阶段时适用，可以选双方额外卡组（表侧）·墓地·除外状态的1张卡回到卡组。
--②：这张卡从场上离开时适用，可以选双方额外卡组（表侧）·墓地·除外状态的最多3张卡回到卡组。
local s,id,o=GetID()
function s.initial_effect(c)
	--① 双方结束阶段时：回卡组1张（选0张即不适用，不开连锁）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e1:SetCode(EVENT_PHASE+PHASE_END)
	e1:SetRange(LOCATION_MZONE+LOCATION_SZONE)
	e1:SetCondition(s.retcon1)
	e1:SetOperation(s.retop1)
	c:RegisterEffect(e1)
	--② 离开场上时适用：可以选最多3张回卡组（选0张即不适用，不开连锁）
	s.reg_leave(c)
	s.cap_rule(c)
end
--额外卡组只认表侧卡
function s.deckfilter(c)
	return c:IsAbleToDeck() and (not c:IsLocation(LOCATION_EXTRA) or c:IsFaceup())
end
function s.getgroup(tp)
	return Duel.GetMatchingGroup(s.deckfilter,tp,LOCATION_EXTRA+LOCATION_GRAVE+LOCATION_REMOVED,LOCATION_EXTRA+LOCATION_GRAVE+LOCATION_REMOVED,nil)
end
--① 每张玻璃球各自每个回合各适用1次（用卡自身记录回合数，不能用玩家 flag 否则全场合计1次）
local used={}
function s.retcon1(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsLocation(LOCATION_MZONE+LOCATION_SZONE) or not c:IsFaceup() then return false end
	if used[c:GetFieldID()]==Duel.GetTurnCount() then return false end
	return s.getgroup(tp):GetCount()>0
end
function s.retop1(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsLocation(LOCATION_MZONE+LOCATION_SZONE) then return end
	--先记「本回合已适用」，选0张也算用掉这次
	used[c:GetFieldID()]=Duel.GetTurnCount()
	local g=s.getgroup(tp)
	if g:GetCount()==0 then return end
	Duel.Hint(HINT_CARD,0,id)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
	local sg=g:Select(tp,0,1,nil)
	if sg:GetCount()==0 then return end
	Duel.HintSelection(sg)
	Duel.SendtoDeck(sg,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
end
--② 本体：给「双重释放」这类外部效果复用时也从这里取
function s.leave_apply(tp,pc)
	if not pc then return end
	local g=s.getgroup(tp)
	if g:GetCount()==0 then return end
	Duel.Hint(HINT_CARD,0,id)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
	local sg=g:Select(tp,0,math.min(3,g:GetCount()),nil)
	if sg:GetCount()==0 then return end
	Duel.HintSelection(sg)
	Duel.SendtoDeck(sg,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
end
--② 全局监听：衍生物自己身上的效果在离场前会被 reset（ocgcore 的衍生物离场分支），
--所以用不带 handler 的全局效果在事件里筛「原本在场上、卡号是本衍生物」的卡
function s.reg_leave(c)
	_G.BLUEFISH_LEAVE_WATCH=_G.BLUEFISH_LEAVE_WATCH or {}
	if _G.BLUEFISH_LEAVE_WATCH[id] then return end
	_G.BLUEFISH_LEAVE_WATCH[id]=true
	local ge=Effect.GlobalEffect()
	ge:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	ge:SetCode(EVENT_LEAVE_FIELD)
	ge:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	ge:SetOperation(s.leavewatch)
	Duel.RegisterEffect(ge,0)
end
function s.leavewatch(e,tp,eg,ep,ev,re,r,rp)
	local g=eg:Filter(Card.IsPreviousLocation,nil,LOCATION_ONFIELD):Filter(Card.IsCode,nil,id)
	for tc in aux.Next(g) do
		s.leave_apply(tc:GetPreviousControler(),tc)
	end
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
		local cap=3
		if Duel.IsPlayerAffectedByEffect(p,65826040)~=nil then cap=5 end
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
