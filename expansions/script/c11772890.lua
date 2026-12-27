--堕落的神圣 陷阱怪兽
local s,id,o=GetID()
function s.initial_effect(c)
	aux.AddCodeList(c,11772850)
	-- ①：发动后变成效果怪兽特殊召唤，自己场上有「堕落的神圣 赛姬」存在的场合可以再把对方1只怪兽除外
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_REMOVE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e1:SetCountLimit(1,id+EFFECT_COUNT_CODE_OATH)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	-- 自己场上没有「堕落的神圣 赛姬」的场合，也能从手卡发动
	local e_hand=Effect.CreateEffect(c)
	e_hand:SetDescription(aux.Stringid(id,1))
	e_hand:SetType(EFFECT_TYPE_SINGLE)
	e_hand:SetCode(EFFECT_TRAP_ACT_IN_HAND)
	e_hand:SetCondition(s.handcon)
	c:RegisterEffect(e_hand)
	-- 自己场上有「堕落的神圣 赛姬」存在的场合，盖放的回合也能发动
	local e_set=Effect.CreateEffect(c)
	e_set:SetDescription(aux.Stringid(id,2))
	e_set:SetType(EFFECT_TYPE_SINGLE)
	e_set:SetProperty(EFFECT_FLAG_SET_AVAILABLE)
	e_set:SetCode(EFFECT_TRAP_ACT_IN_SET_TURN)
	e_set:SetCondition(s.actcon)
	c:RegisterEffect(e_set)
	-- 监听在怪兽区域存在期间发动的陷阱卡（供②效果判断）
	local e2reg=Effect.CreateEffect(c)
	e2reg:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e2reg:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e2reg:SetCode(EVENT_CHAINING)
	e2reg:SetRange(LOCATION_MZONE)
	e2reg:SetOperation(s.regop)
	c:RegisterEffect(e2reg)
	-- ②：用这张卡的效果特召的场合，1回合1次，陷阱卡发动时用包含「堕落的神圣 赛姬」的怪兽进行同调召唤
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,3))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCode(EVENT_CHAIN_SOLVED)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1)
	e2:SetCondition(s.syncon)
	e2:SetTarget(s.syntg)
	e2:SetOperation(s.synop)
	c:RegisterEffect(e2)
	-- ③：场上的这张卡因对方从场上离开的场合，变成效果怪兽特殊召唤
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,4))
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_DAMAGE_STEP)
	e3:SetCode(EVENT_LEAVE_FIELD)
	e3:SetCondition(s.spcon)
	e3:SetTarget(s.sptg)
	e3:SetOperation(s.spop)
	c:RegisterEffect(e3)
end
function s.cfilter(c)
	return c:IsFaceup() and c:IsCode(11772850)
end
function s.handcon(e)
	return not Duel.IsExistingMatchingCard(s.cfilter,e:GetHandlerPlayer(),LOCATION_ONFIELD,0,1,nil)
end
function s.actcon(e)
	return Duel.IsExistingMatchingCard(s.cfilter,e:GetHandlerPlayer(),LOCATION_ONFIELD,0,1,nil)
end
function s.can_ss_monster(tp)
	return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and Duel.IsPlayerCanSpecialSummonMonster(tp,id,0,TYPE_MONSTER+TYPE_EFFECT+TYPE_TUNER+TYPE_TRAP+TYPE_CONTINUOUS,1500,1500,4,RACE_FAIRY,ATTRIBUTE_LIGHT)
end
function s.spmonster(c,tp)
	c:AddMonsterAttribute(TYPE_EFFECT+TYPE_TUNER+TYPE_TRAP+TYPE_CONTINUOUS)
	if Duel.SpecialSummonStep(c,0,tp,tp,true,false,POS_FACEUP) then
		c:RegisterFlagEffect(id,RESET_EVENT+RESETS_STANDARD,0,1)
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetCode(EFFECT_CHANGE_RACE)
		e1:SetValue(RACE_FAIRY)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		c:RegisterEffect(e1,true)
		local e2=e1:Clone()
		e2:SetCode(EFFECT_CHANGE_ATTRIBUTE)
		e2:SetValue(ATTRIBUTE_LIGHT)
		c:RegisterEffect(e2,true)
		local e3=e1:Clone()
		e3:SetCode(EFFECT_CHANGE_LEVEL)
		e3:SetValue(4)
		c:RegisterEffect(e3,true)
		local e4=e1:Clone()
		e4:SetCode(EFFECT_SET_BASE_ATTACK)
		e4:SetValue(1500)
		c:RegisterEffect(e4,true)
		local e5=e1:Clone()
		e5:SetCode(EFFECT_SET_BASE_DEFENSE)
		e5:SetValue(1500)
		c:RegisterEffect(e5,true)
	end
	return Duel.SpecialSummonComplete()>0
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return s.can_ss_monster(tp) end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,0,1-tp,LOCATION_MZONE)
end
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) or not s.can_ss_monster(tp) then return end
	if s.spmonster(c,tp)
		and Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_ONFIELD,0,1,nil)
		and Duel.IsExistingMatchingCard(Card.IsAbleToRemove,tp,0,LOCATION_MZONE,1,nil)
		and Duel.SelectYesNo(tp,aux.Stringid(id,5)) then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
		local rg=Duel.SelectMatchingCard(tp,Card.IsAbleToRemove,tp,0,LOCATION_MZONE,1,1,nil)
		if #rg>0 then
			Duel.HintSelection(rg)
			Duel.Remove(rg,POS_FACEUP,REASON_EFFECT)
		end
	end
end
function s.regop(e,tp,eg,ep,ev,re,r,rp)
	if not (re:IsHasType(EFFECT_TYPE_ACTIVATE) and re:IsActiveType(TYPE_TRAP)) then return end
	local c=e:GetHandler()
	local flag=c:GetFlagEffectLabel(id+1)
	if flag then
		c:SetFlagEffectLabel(id+1,flag|(1<<(ev-1)))
	else
		c:RegisterFlagEffect(id+1,RESET_EVENT+RESETS_STANDARD+RESET_CHAIN,0,1,1<<(ev-1))
	end
end
function s.syncon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local flag=c:GetFlagEffectLabel(id+1)
	return c:GetFlagEffect(id)>0 and flag and (flag&(1<<(ev-1)))~=0
		and re:IsHasType(EFFECT_TYPE_ACTIVATE) and re:IsActiveType(TYPE_TRAP)
end
function s.psyfilter(c)
	return c:IsFaceup() and c:IsCode(11772850)
end
function s.synfilter(c,pg)
	return pg:IsExists(function(mc) return c:IsSynchroSummonable(mc) end,1,nil)
end
function s.syntg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		local pg=Duel.GetMatchingGroup(s.psyfilter,tp,LOCATION_MZONE,0,nil)
		return #pg>0 and Duel.IsExistingMatchingCard(s.synfilter,tp,LOCATION_EXTRA,0,1,nil,pg)
	end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
function s.synop(e,tp,eg,ep,ev,re,r,rp)
	local pg=Duel.GetMatchingGroup(s.psyfilter,tp,LOCATION_MZONE,0,nil)
	if #pg==0 then return end
	local g=Duel.GetMatchingGroup(s.synfilter,tp,LOCATION_EXTRA,0,nil,pg)
	if #g>0 then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
		local sc=g:Select(tp,1,1,nil):GetFirst()
		local mg=pg:Filter(function(mc) return sc:IsSynchroSummonable(mc) end,nil)
		local mc=mg:GetFirst()
		if #mg>1 then
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SMATERIAL)
			mc=mg:Select(tp,1,1,nil):GetFirst()
		end
		Duel.SynchroSummon(tp,sc,mc)
	end
end
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsPreviousLocation(LOCATION_ONFIELD) and c:IsPreviousControler(tp)
		and c:GetReasonPlayer()==1-tp
		and (c:IsLocation(LOCATION_HAND+LOCATION_GRAVE) or (c:IsLocation(LOCATION_REMOVED) and c:IsFaceup()))
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return s.can_ss_monster(tp) end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) or not s.can_ss_monster(tp) then return end
	s.spmonster(c,tp)
end
