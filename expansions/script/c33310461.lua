--织巢之眼 命指护父
--c33310461
local s,id=GetID()

s.VHisc_WEAVENEST=true
s.VHisc_MINGZHI=true
local CARD_RYOSHU=33310451
local CARD_OYA=33310465
local COUNTER_EYE=0xa559	--预知眼指示物
local EYE_LIMIT=30

function s.initial_effect(c)
	--连接召唤手续
	c:EnableReviveLimit()
	aux.AddLinkProcedure(c,nil,2,99,s.lcheck)
	--预知眼指示物
	c:EnableCounterPermit(COUNTER_EYE)
	c:SetCounterLimit(COUNTER_EYE,EYE_LIMIT)
	--①：这张卡特殊召唤成功的场合，在这张卡上放置30个预知眼指示物
	--（不入连锁，不进行“发动”，特殊召唤成功时立即处理）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetOperation(s.ctop)
	c:RegisterEffect(e1)
	--②：「织巢」或「命指」卡进行战斗的攻击宣言时
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCode(EVENT_ATTACK_ANNOUNCE)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,EFFECT_COUNT_CODE_CHAIN)
	e2:SetCondition(s.atkcon)
	e2:SetCost(s.eyecost)
	e2:SetOperation(s.atkop)
	c:RegisterEffect(e2)
	--②：「织巢」或「命指」卡成为效果的对象时
	local e3=e2:Clone()
	e3:SetProperty(EFFECT_FLAG_DAMAGE_STEP)
	e3:SetCode(EVENT_BECOME_TARGET)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCondition(s.betcon)
	e3:SetOperation(s.betop)
	c:RegisterEffect(e3)
	--③：给予「斩烬织巢之刃 良秀」守备力上升效果
	local ge1=Effect.CreateEffect(c)
	ge1:SetDescription(aux.Stringid(id,3))
	ge1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	ge1:SetCode(EVENT_BATTLE_START)
	ge1:SetCondition(s.defcon)
	ge1:SetOperation(s.defop)
	local e5=Effect.CreateEffect(c)
	e5:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_GRANT)
	e5:SetRange(LOCATION_GRAVE)
	e5:SetTargetRange(LOCATION_MZONE,0)
	e5:SetCondition(s.grantcon)
	e5:SetTarget(s.granttg)
	e5:SetLabelObject(ge1)
	c:RegisterEffect(e5)
	--③：给予「斩烬织巢之刃 良秀」双倍贯穿伤害效果
	local ge2=Effect.CreateEffect(c)
	ge2:SetDescription(aux.Stringid(id,3))
	ge2:SetType(EFFECT_TYPE_SINGLE)
	ge2:SetCode(EFFECT_PIERCE)
	ge2:SetValue(DOUBLE_DAMAGE)
	local e6=e5:Clone()
	e6:SetLabelObject(ge2)
	c:RegisterEffect(e6)
end

--连接素材
function s.matfilter(c)
	return c.VHisc_WEAVENEST or c.VHisc_MINGZHI
end

function s.lcheck(g,lc,sumtype,tp)
	return g:IsExists(s.matfilter,1,nil)
end

--「织巢」或「命指」卡
function s.protfilter(c)
	return c:IsFaceup() and (c.VHisc_WEAVENEST or c.VHisc_MINGZHI)
end

--①：放置预知眼指示物（不入连锁）
function s.ctop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsFaceup() then return end
	local ct=c:GetCounter(COUNTER_EYE)
	if ct>=EYE_LIMIT then return end
	local num=EYE_LIMIT-ct
	if c:IsCanAddCounter(COUNTER_EYE,num) then
		c:AddCounter(COUNTER_EYE,num)
	end
end

--②：取除这张卡上放置的10个预知眼指示物
function s.eyecost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsCanRemoveCounter(tp,COUNTER_EYE,10,REASON_COST) end
	c:RemoveCounter(tp,COUNTER_EYE,10,REASON_COST)
end

--②：攻击宣言时
function s.atkcon(e,tp,eg,ep,ev,re,r,rp)
	local tc=Duel.GetAttacker()
	local ac=Duel.GetAttackTarget()
	return tc~=nil and ac~=nil and(s.protfilter(tc) or s.protfilter(ac))
end

function s.atkop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	aux.SelectFromOptions(tp,{true,aux.Stringid(id,3)})
	--Duel.Hint(HINT_MESSAGE,1-tp,aux.Stringid(id,3))
	local g=Group.__add(Duel.GetAttacker(),Duel.GetAttackTarget())
	local tc=g:GetFirst()
	while tc do
		if tc and tc:IsRelateToBattle() and s.protfilter(tc) then
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
			e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE+EFFECT_FLAG_CANNOT_DISABLE)
			e1:SetRange(LOCATION_MZONE)
			e1:SetValue(1)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_DAMAGE)
			tc:RegisterEffect(e1)
		end
		tc=g:GetNext()
	end
	s.overlayop(e,tp,eg,ep,ev,re,r,rp)
end

--②：成为效果的对象时
function s.betcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(s.protfilter,1,nil)
end

function s.betop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	aux.SelectFromOptions(tp,{true,aux.Stringid(id,3)})
	--Duel.Hint(HINT_MESSAGE,1-tp,aux.Stringid(id,3))
	local g=eg:Filter(s.protfilter,nil)
	local tc=g:GetFirst()
	while tc do
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_IMMUNE_EFFECT)
		e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE+EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetRange(LOCATION_MZONE)
		e1:SetLabelObject(re)
		e1:SetValue(s.efilter)
		e1:SetReset(RESET_CHAIN)
		tc:RegisterEffect(e1)
		tc=g:GetNext()
	end
	s.overlayop(e,tp,eg,ep,ev,re,r,rp)
end

function s.efilter(e,te)
	return te==e:GetLabelObject() --and te:GetOwnerPlayer()~=e:GetHandlerPlayer()
end

--②：那之后，这张卡上没有预知眼指示物放置的场合，
--把持有这个卡名的1只超量怪兽在这张卡上面重叠当作超量召唤从额外卡组特殊召唤
function s.oyafilter(c,e,tp)
	return c:IsType(TYPE_XYZ) and (c:IsCode(CARD_OYA) or c:IsCode(id))
		and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_XYZ,tp,false,false)
end

function s.overlayop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) or not c:IsFaceup() then return end
	if c:GetCounter(COUNTER_EYE)>0 then return end
	local g=Duel.GetMatchingGroup(s.oyafilter,tp,LOCATION_EXTRA,0,nil,e,tp)
	if g:GetCount()==0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local tc=g:Select(tp,1,1,nil):GetFirst()
	if not tc then return end
	local mg=Group.FromCards(c)
	tc:SetMaterial(mg)
	Duel.Overlay(tc,mg)
	Duel.SpecialSummon(tc,SUMMON_TYPE_XYZ,tp,tp,false,false,POS_FACEUP)
	tc:CompleteProcedure()
end

--③
function s.grantcon(e)
	return e:GetHandler():IsReason(REASON_DESTROY)
end

function s.gravefilter(c)
	return c:IsCode(id) and c:IsReason(REASON_DESTROY) and not c:IsDisabled()
end

function s.granttg(e,c)
	if not c:IsFaceup() or not c:IsCode(CARD_RYOSHU) then return false end
	local h=e:GetHandler()
	local g=Duel.GetMatchingGroup(s.gravefilter,h:GetControler(),LOCATION_GRAVE,0,nil)
	local tc=g:GetFirst()
	while tc do
		if tc~=h and tc:GetFieldID()<h:GetFieldID() then return false end
		tc=g:GetNext()
	end
	c:RegisterFlagEffect(33310451,RESET_EVENT+RESETS_STANDARD,EFFECT_FLAG_CLIENT_HINT,1,0,aux.Stringid(id,2))
	return true
end

function s.defcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c==Duel.GetAttacker() or c==Duel.GetAttackTarget()
end

function s.defop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	--if not c:IsRelateToEffect(e) or not c:IsFaceup() then return end
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_UPDATE_DEFENSE)
	e1:SetValue(300)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EFFECT_UPDATE_ATTACK)
	c:RegisterEffect(e2)
end
