--离子球衍生物
--①：只要这张卡在场上存在，自己1回合1次可以把速攻魔法·陷阱卡在盖放的回合发动。
--②：这张卡从场上离开时适用，可以从以下效果选择1个适用。
--    ●选自己卡组·墓地1张「蓝色肥鱼」魔法·陷阱卡盖放。
--    ●用自身的方法进行1次怪兽的特殊召唤。
local s,id,o=GetID()
--「盖放回合发动」的许可本回合是否已经用过（多张离子球共享1次）
local USED_FLAG=65826099
function s.initial_effect(c)
	--① 盖放的回合就能发动速攻魔法/陷阱（两类共用1次）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_SET_AVAILABLE)
	e1:SetCode(EFFECT_TRAP_ACT_IN_SET_TURN)
	e1:SetDescription(aux.Stringid(id,4))
	e1:SetRange(LOCATION_MZONE+LOCATION_SZONE)
	e1:SetCountLimit(1,id)
	e1:SetTargetRange(LOCATION_SZONE,0)
	e1:SetCost(s.permcost)
	c:RegisterEffect(e1)
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetProperty(EFFECT_FLAG_SET_AVAILABLE)
	e2:SetCode(EFFECT_QP_ACT_IN_SET_TURN)
	e2:SetDescription(aux.Stringid(id,4))
	e2:SetRange(LOCATION_MZONE+LOCATION_SZONE)
	e2:SetCountLimit(1,id)
	e2:SetTargetRange(LOCATION_SZONE,0)
	e2:SetCost(s.permcost)
	c:RegisterEffect(e2)
	--记录：本回合已经用许可发动过盖放的速攻魔法·陷阱（引擎只检查许可的 count_limit 与 cost，
	--多张离子球时各自的 count 不会互通，所以额外用玩家 flag 兜住「1回合1次」）
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e3:SetCode(EVENT_CHAINING)
	e3:SetRange(LOCATION_MZONE+LOCATION_SZONE)
	e3:SetOperation(s.userecop)
	c:RegisterEffect(e3)
	--② 离开场上时适用：二选一（也可以选「不适用」，不开连锁）
	s.reg_leave(c)
	s.cap_rule(c)
end
function s.permcost(e,tp)
	return Duel.GetFlagEffect(tp,USED_FLAG)==0
end
function s.userecop(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetFlagEffect(tp,USED_FLAG)~=0 then return end
	local rc=re:GetHandler()
	if not rc or rc:GetControler()~=tp then return end
	if not re:IsHasType(EFFECT_TYPE_ACTIVATE) then return end
	if rc:GetLocation()~=LOCATION_SZONE then return end
	if not rc:IsStatus(STATUS_SET_TURN) then return end
	Duel.RegisterFlagEffect(tp,USED_FLAG,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,0,1)
end
function s.ssetfilter(c)
	return c:IsSetCard(0xaa32) and c:IsType(TYPE_SPELL+TYPE_TRAP) and c:IsSSetable()
end
function s.scfilter(c)
	for _,st in pairs({0,SUMMON_TYPE_FUSION,SUMMON_TYPE_SYNCHRO,SUMMON_TYPE_XYZ,SUMMON_TYPE_LINK,SUMMON_TYPE_SPECIAL,SUMMON_VALUE_SELF}) do
		if c:IsSpecialSummonable(st) then return true end
	end
	return false
end
--② 本体：给「双重释放」这类外部效果复用时也从这里取
function s.leave_apply(tp,pc)
	local b1=Duel.IsExistingMatchingCard(s.ssetfilter,tp,LOCATION_DECK+LOCATION_GRAVE,0,1,nil)
	local b2=Duel.IsExistingMatchingCard(s.scfilter,tp,0xff,0,1,nil)
	local list={}
	if b1 then list[#list+1]={aux.Stringid(id,1),1} end
	if b2 then list[#list+1]={aux.Stringid(id,2),2} end
	if #list==0 then return end
	list[#list+1]={aux.Stringid(id,3),0}
	local idx=0
	if #list==2 then
		idx=Duel.SelectOption(tp,list[1][1],list[2][1])
	else
		idx=Duel.SelectOption(tp,list[1][1],list[2][1],list[3][1])
	end
	local act=list[idx+1][2]
	if act==0 then return end
	Duel.Hint(HINT_CARD,0,id)
	if act==1 then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)
		local tc=Duel.SelectMatchingCard(tp,s.ssetfilter,tp,LOCATION_DECK+LOCATION_GRAVE,0,1,1,nil):GetFirst()
		if not tc then return end
		Duel.SSet(tp,tc)
	else
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
		local sg=Duel.GetMatchingGroup(s.scfilter,tp,0xff,0,nil):Select(tp,1,1,nil)
		local sc=sg:GetFirst()
		if not sc then return end
		for _,st in pairs({0,SUMMON_TYPE_FUSION,SUMMON_TYPE_SYNCHRO,SUMMON_TYPE_XYZ,SUMMON_TYPE_LINK,SUMMON_TYPE_SPECIAL,SUMMON_VALUE_SELF}) do
			if sc:IsSpecialSummonable(st) then
				Duel.SpecialSummonRule(tp,sc,st)
				return
			end
		end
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
