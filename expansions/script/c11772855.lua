--堕落的神圣 同调怪兽
local s,id,o=GetID()
function s.initial_effect(c)
	aux.AddCodeList(c,11772850)
	-- 同调召唤：调整+「堕落的神圣 赛姬」
	aux.AddSynchroProcedure(c,nil,aux.NonTuner(Card.IsCode,11772850),1,1)
	c:EnableReviveLimit()
	-- ①：同调召唤的场合，从卡组·墓地把2张记述「堕落的神圣 赛姬」卡名的陷阱卡加入手卡或盖放，那之后除外1张卡
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH+CATEGORY_LEAVE_GRAVE+CATEGORY_REMOVE)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.thcon)
	e1:SetTarget(s.thtg)
	e1:SetOperation(s.thop)
	c:RegisterEffect(e1)
	-- ②：自己·对方回合，以对方场上1只怪兽为对象，墓地1张陷阱卡除外，对方必须把那只怪兽除外
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_REMOVE+CATEGORY_TOHAND+CATEGORY_LEAVE_GRAVE)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_MZONE)
	e2:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e2:SetCountLimit(1,id+1)
	e2:SetTarget(s.rmtg)
	e2:SetOperation(s.rmop)
	c:RegisterEffect(e2)
end
function s.thfilter(c)
	return c:IsType(TYPE_TRAP) and aux.IsCodeListed(c,11772850) and (c:IsAbleToHand() or c:IsSSetable())
end
function s.thcheck(g,tp)
	if g:GetClassCount(Card.GetCode)~=#g then return false end
	return g:FilterCount(Card.IsAbleToHand,nil)==#g
		or (Duel.GetLocationCount(tp,LOCATION_SZONE)>=#g and g:FilterCount(Card.IsSSetable,nil)==#g)
end
function s.thcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_SYNCHRO)
end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	local g=Duel.GetMatchingGroup(s.thfilter,tp,LOCATION_DECK+LOCATION_GRAVE,0,nil)
	if chk==0 then
		return g:CheckSubGroup(s.thcheck,2,2,tp)
			and Duel.IsExistingMatchingCard(Card.IsAbleToRemove,tp,LOCATION_HAND+LOCATION_ONFIELD+LOCATION_GRAVE,0,1,nil)
	end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,0,tp,LOCATION_DECK+LOCATION_GRAVE)
	Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,nil,0,tp,0)
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,tp,LOCATION_HAND+LOCATION_ONFIELD+LOCATION_GRAVE)
end
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	local g=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.thfilter),tp,LOCATION_DECK+LOCATION_GRAVE,0,nil)
	if not g:CheckSubGroup(s.thcheck,2,2,tp) then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_OPERATECARD)
	local sg=g:SelectSubGroup(tp,s.thcheck,false,2,2,tp)
	if not sg or #sg~=2 then return end
	local b1=sg:FilterCount(Card.IsAbleToHand,nil)==2
	local b2=Duel.GetLocationCount(tp,LOCATION_SZONE)>=2 and sg:FilterCount(Card.IsSSetable,nil)==2
	local op=0
	if b1 and b2 then
		op=Duel.SelectOption(tp,aux.Stringid(id,2),aux.Stringid(id,3))
	elseif b1 then
		op=0
	elseif b2 then
		op=1
	else
		return
	end
	local ct=0
	if op==0 then
		ct=Duel.SendtoHand(sg,nil,REASON_EFFECT)
		if ct>0 then
			Duel.ConfirmCards(1-tp,sg)
		end
	else
		ct=Duel.SSet(tp,sg)
	end
	if ct>0 then
		Duel.BreakEffect()
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
		local rg=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(Card.IsAbleToRemove),tp,LOCATION_HAND+LOCATION_ONFIELD+LOCATION_GRAVE,0,1,1,nil)
		if #rg>0 then
			Duel.Remove(rg,POS_FACEUP,REASON_EFFECT)
		end
	end
end
function s.rmfilter(c)
	return c:IsType(TYPE_TRAP) and c:IsAbleToRemove()
end
function s.oprmfilter(c,tp)
	return c:IsAbleToRemove(1-tp,POS_FACEUP,REASON_RULE)
end
function s.psyfilter(c)
	return (c:IsLocation(LOCATION_GRAVE) or c:IsFaceup()) and c:IsCode(11772850)
end
function s.thfilter2(c)
	return c:IsType(TYPE_TRAP) and c:IsAbleToHand()
end
function s.rmtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(1-tp) and s.oprmfilter(chkc,tp) end
	if chk==0 then
		return Duel.IsExistingTarget(s.oprmfilter,tp,0,LOCATION_MZONE,1,nil,tp)
			and Duel.IsExistingMatchingCard(s.rmfilter,tp,LOCATION_GRAVE,0,1,nil)
	end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
	local g=Duel.SelectTarget(tp,s.oprmfilter,tp,0,LOCATION_MZONE,1,1,nil,tp)
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,g,1,0,0)
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,tp,LOCATION_GRAVE)
	Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,nil,1,tp,0)
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,0,tp,LOCATION_GRAVE)
end
function s.rmop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.rmfilter),tp,LOCATION_GRAVE,0,1,1,nil)
	if #g>0 and Duel.Remove(g,POS_FACEUP,REASON_EFFECT)~=0 then
		local tc=Duel.GetFirstTarget()
		if tc:IsRelateToEffect(e) and tc:IsControler(1-tp)
			and Duel.Remove(tc,POS_FACEUP,REASON_RULE,1-tp)~=0 then
			if Duel.IsExistingMatchingCard(s.psyfilter,tp,LOCATION_ONFIELD+LOCATION_GRAVE,0,1,nil)
				and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.thfilter2),tp,LOCATION_GRAVE,0,1,nil)
				and Duel.SelectYesNo(tp,aux.Stringid(id,4)) then
				Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
				local sg=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.thfilter2),tp,LOCATION_GRAVE,0,1,1,nil)
				if #sg>0 then
					Duel.SendtoHand(sg,nil,REASON_EFFECT)
				end
			end
		end
	end
end
