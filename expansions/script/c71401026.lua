--花忆-「翳」
function c71401026.initial_effect(c)
	if not (yume and yume.heart_crystals) then
		yume=yume or {}
		yume.import_flag=true
		c:CopyEffect(71401001,0)
		yume.import_flag=false
	end
	--①：超量怪兽特殊召唤的场合，手卡的这张卡当作永续陷阱卡放置
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(71401001,3))
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,71401026)
	e1:SetCondition(c71401026.con1)
	e1:SetTarget(c71401026.tg1)
	e1:SetOperation(c71401026.op1)
	c:RegisterEffect(e1)
	--②：永续陷阱状态，对方回合，以对方场上·墓地1张卡为对象
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(71401026,0))
	e2:SetCategory(CATEGORY_REMOVE+CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCountLimit(1,71501026)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e2:SetCondition(c71401026.con2)
	e2:SetTarget(c71401026.tg2)
	e2:SetOperation(c71401026.op2)
	c:RegisterEffect(e2)
	yume.heart_crystals.Counter()
end
function c71401026.cfilter(c,tp)
	return c:IsType(TYPE_XYZ) and c:IsSummonPlayer(tp)
end
function c71401026.con1(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(c71401026.cfilter,1,nil,tp)
end
function c71401026.tg1(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		and c:CheckUniqueOnField(tp)
		and Duel.GetCustomActivityCount(71401001,tp,ACTIVITY_CHAIN)==0 end
end
function c71401026.op1(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 then return end
	if Duel.MoveToField(c,tp,tp,LOCATION_SZONE,POS_FACEUP,true) then
		local e1=Effect.CreateEffect(c)
		e1:SetCode(EFFECT_CHANGE_TYPE)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD-RESET_TURN_SET)
		e1:SetValue(TYPE_TRAP+TYPE_CONTINUOUS)
		c:RegisterEffect(e1)
		yume.heart_crystals.regCostLimit(e,tp)
	end
end
function c71401026.con2(e,tp,eg,ep,ev,re,r,rp)
	return Duel.GetTurnPlayer()==1-tp
		and e:GetHandler():GetType()==TYPE_TRAP+TYPE_CONTINUOUS
end
function c71401026.ovfilter(c)
	return c:IsFaceup() and c:IsRace(RACE_SPELLCASTER) and c:IsType(TYPE_XYZ)
end
function c71401026.matfilter(c)
	return (c:IsLocation(LOCATION_GRAVE) or c:IsFaceup()) and not c:IsForbidden()
end
function c71401026.xmatfilter(c)
	return c:IsFaceup() and c:IsType(TYPE_MONSTER)
end
function c71401026.xyzfilter(c,mg)
	return c:IsRace(RACE_SPELLCASTER) and c:IsType(TYPE_XYZ) and c:IsXyzSummonable(mg)
end
function c71401026.tfilter(c)
	return c:IsLocation(LOCATION_MZONE) or c:IsLocation(LOCATION_GRAVE)
end
function c71401026.tg2(e,tp,eg,ep,ev,re,r,rp,chk)
	if chkc then return chkc:IsControler(1-tp) and c71401026.tfilter(chkc) end
	if chk==0 then
		return Duel.IsExistingTarget(c71401026.tfilter,tp,0,LOCATION_MZONE+LOCATION_GRAVE,1,nil)
			and Duel.IsExistingMatchingCard(c71401026.ovfilter,tp,LOCATION_MZONE,0,1,nil)
			and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(c71401026.matfilter),tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil)
			and Duel.GetCustomActivityCount(71401001,tp,ACTIVITY_CHAIN)==0
	end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
	Duel.SelectTarget(tp,c71401026.tfilter,tp,0,LOCATION_MZONE+LOCATION_GRAVE,1,1,nil)
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,1-tp,LOCATION_MZONE+LOCATION_GRAVE)
end
function c71401026.op2(e,tp,eg,ep,ev,re,r,rp)
	local tc=Duel.GetFirstTarget()
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)
	local ov=Duel.SelectMatchingCard(tp,c71401026.ovfilter,tp,LOCATION_MZONE,0,1,1,nil):GetFirst()
	if not ov then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_XMATERIAL)
	local mg=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(c71401026.matfilter),tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,1,nil)
	if mg:GetCount()>0 then
		Duel.Overlay(ov,mg)
	end
	if tc and ((tc:IsLocation(LOCATION_MZONE) and tc:IsFaceup()) or tc:IsLocation(LOCATION_GRAVE)) then
		Duel.Remove(tc,POS_FACEUP,REASON_EFFECT)
	end
	yume.heart_crystals.regCostLimit(e,tp)
	--自己场上有魔法师族怪兽存在的场合，可以再进行1只魔法师族超量怪兽的超量召唤
	if not Duel.IsExistingMatchingCard(aux.FilterBoolFunction(Card.IsRace,RACE_SPELLCASTER),tp,LOCATION_MZONE,0,1,nil) then return end
	local xmg=Duel.GetMatchingGroup(c71401026.xmatfilter,tp,LOCATION_MZONE,0,nil)
	local xg=Duel.GetMatchingGroup(c71401026.xyzfilter,tp,LOCATION_EXTRA,0,nil,xmg)
	if xg:GetCount()==0 then return end
	if not Duel.SelectYesNo(tp,aux.Stringid(71401026,1)) then return end
	Duel.BreakEffect()
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local sg=xg:Select(tp,1,1,nil)
	local sc=sg:GetFirst()
	if sc then
		Duel.XyzSummon(tp,sc,xmg,1,#xmg)
	end
end
