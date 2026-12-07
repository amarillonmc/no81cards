--冰球衍生物
--①：和这张卡相邻的卡以及和这张卡相同纵列的自己的卡不会被效果破坏。
--②：这张卡从场上离开时适用，原本和这张卡相邻的卡以及和这张卡相同纵列的自己的卡直到回合结束时不受对方的效果影响。
local s,id,o=GetID()
function s.initial_effect(c)
	--① 相邻·同纵列的自己卡不会被效果破坏（时适用，不开连锁）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_SET_AVAILABLE)
	e1:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
	e1:SetRange(LOCATION_MZONE+LOCATION_SZONE)
	e1:SetTarget(s.protfilter)
	e1:SetValue(1)
	c:RegisterEffect(e1)
	--② 离开场上时适用：原本相邻·同纵列的自己卡这回合不受对方效果影响（不开连锁）
	s.reg_leave(c)
	s.cap_rule(c)
end
--纵列：自己 seq 就是列，对手是镜像列（seq0 在最右）
function s.col(p,seq)
	if p==0 then return seq end
	return 4-seq
end
--① 保护对象：和这张卡相邻的自己的卡 + 同纵列的自己的卡
function s.protfilter(e,c)
	local tc=e:GetHandler()
	if not tc:IsLocation(LOCATION_ONFIELD) then return false end
	local tp=tc:GetControler()
	if c:GetControler()~=tp then return false end
	if c:GetColumnGroup():IsContains(tc) then return true end
	return c:GetLocation()==tc:GetLocation() and math.abs(c:GetSequence()-tc:GetSequence())==1
end
--② 对象：用离场前的位置判定
function s.immfilter(c,tp,pl,cl,cs)
	if c:GetControler()~=tp then return false end
	if s.col(c:GetControler(),c:GetSequence())==s.col(pl,cs) then return true end
	return c:GetLocation()==cl and math.abs(c:GetSequence()-cs)==1
end
function s.immval(e,te)
	return te:GetOwnerPlayer()~=e:GetHandlerPlayer()
end
--② 本体：给「双重释放」这类外部效果复用时也从这里取
function s.leave_apply(tp,pc)
	if not pc then return end
	local pl,cl,cs=pc:GetPreviousControler(),pc:GetPreviousLocation(),pc:GetPreviousSequence()
	local g=Duel.GetMatchingGroup(s.immfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,nil,tp,pl,cl,cs)
	if g:GetCount()==0 then return end
	Duel.Hint(HINT_CARD,0,id)
	for tc in aux.Next(g) do
		local e1=Effect.CreateEffect(tc)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_IMMUNE_EFFECT)
		e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE+EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetRange(LOCATION_ONFIELD)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		e1:SetValue(s.immval)
		tc:RegisterEffect(e1)
	end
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
