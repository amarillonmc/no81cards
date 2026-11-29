--闪耀的一等星 风野灯织
function c28315443.initial_effect(c)
	--illumination spsummon
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(28315443,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TODECK)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,28315443)
	e1:SetCondition(c28315443.icon)
	e1:SetTarget(c28315443.sptg)
	e1:SetCost(c28315443.cost)
	e1:SetOperation(c28315443.spop)
	e1:SetLabel(1)
	c:RegisterEffect(e1)
	local e0=e1:Clone()
	e0:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e0:SetType(EFFECT_TYPE_QUICK_O)
	e0:SetCode(EVENT_FREE_CHAIN)
	e0:SetCondition(c28315443.qcon)
	c:RegisterEffect(e0)
	--set
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(28315443,1))
	e2:SetCategory(CATEGORY_SSET+CATEGORY_MSET+CATEGORY_SPECIAL_SUMMON+CATEGORY_TOGRAVE+CATEGORY_DECKDES)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_SUMMON_SUCCESS)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	--e2:SetCountLimit(1,28315443+1)
	e2:SetCost(c28315443.setcost)
	e2:SetTarget(c28315443.settg)
	e2:SetOperation(c28315443.setop)
	c:RegisterEffect(e2)
	local e3=e2:Clone()
	e3:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e3)
end
function c28315443.icon(e,tp,eg,ep,ev,re,r,rp)
	return not (Duel.IsPlayerAffectedByEffect(tp,28361833)~=nil and e:GetHandler():IsOriginalSetCard(0x283))
end
function c28315443.qcon(e,tp,eg,ep,ev,re,r,rp)
	return Duel.IsPlayerAffectedByEffect(tp,28361833)~=nil and e:GetHandler():IsOriginalSetCard(0x283)
end
function c28315443.tdfilter(c)
	return c:IsFaceupEx() and c:IsAbleToDeck()--c:IsType(TYPE_MONSTER+TYPE_SPELL) and 
end
function c28315443.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc,exc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE+LOCATION_REMOVED) and c28315443.tdfilter(chkc) end
	if chk==0 then return Duel.GetMZoneCount(tp)>0 and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) and Duel.IsExistingTarget(c28315443.tdfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,LOCATION_GRAVE+LOCATION_REMOVED,1,exc) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
	local g=Duel.SelectTarget(tp,c28315443.tdfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,LOCATION_GRAVE+LOCATION_REMOVED,1,3,nil)
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
	Duel.SetOperationInfo(0,CATEGORY_TODECK,g,g:GetCount(),0,0)
end
function c28315443.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local tg=Duel.GetTargetsRelateToChain()
	if c:IsRelateToChain() and Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)~=0 and Duel.SendtoDeck(tg,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)~=0 then
		local ct=Duel.GetOperatedGroup():FilterCount(Card.IsLocation,nil,LOCATION_DECK+LOCATION_EXTRA)
		local g=Duel.GetMatchingGroup(Card.IsFaceup,tp,LOCATION_MZONE,0,nil):Filter(Card.IsRace,nil,RACE_FAIRY)
		if ct==0 or #g==0 or not Duel.SelectYesNo(tp,aux.Stringid(28315443,3)) then return end
		Duel.BreakEffect()
		local tc=g:GetFirst()
		if #g>1 then
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)
			tc=g:Select(tp,1,1,nil):GetFirst()
		end
		Duel.HintSelection(Group.FromCards(tc))
		local e0=Effect.CreateEffect(c)
		e0:SetType(EFFECT_TYPE_SINGLE)
		e0:SetCode(EFFECT_UPDATE_LEVEL)
		e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e0:SetValue(3)
		e0:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e0)
	end
end
function c28315443.setcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsPlayerCanDiscardDeckAsCost(tp,1) end
	Duel.DiscardDeck(tp,1,REASON_COST)
end
function c28315443.setfilter(c,e,tp)
	return c:IsSetCard(0x283) and (c:IsSSetable() or c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEDOWN_DEFENSE))
end
function c28315443.gcheck(g,tp,mt,st)
	return g:FilterCount(Card.IsType,nil,TYPE_MONSTER)<=mt and g:FilterCount(Card.IsType,nil,TYPE_FIELD)<=1 and g:FilterCount(Card.IsType,nil,TYPE_SPELL+TYPE_TRAP)-g:FilterCount(Card.IsType,nil,TYPE_FIELD)<=st and g:GetClassCount(Card.GetLocation)==#g 
end
function c28315443.settg(e,tp,eg,ep,ev,re,r,rp,chk,chkc,exc)
	local mt=Duel.IsPlayerAffectedByEffect(tp,59822133) and Duel.GetMZoneCount(tp)>0 and 1 or Duel.GetMZoneCount(tp)
	local st=(not e:IsHasType(EFFECT_TYPE_ACTIVATE) or e:GetHandler():IsOnField()) and Duel.GetSZoneCount(tp) or Duel.GetSZoneCount(tp)-1
	local exg=e:IsHasType(EFFECT_TYPE_ACTIVATE) and Group.FromCards(e:GetHandler()) or Group.CreateGroup()
	if exc then exg:AddCard(exc) end
	local g=Duel.GetMatchingGroup(c28315443.setfilter,tp,LOCATION_HAND+LOCATION_DECK,0,exg,e,tp)
	if chk==0 then return g:CheckSubGroup(c28315443.gcheck,1,2,tp,mt,st) end
end
function c28315443.tgfilter(c)
	return c:IsSetCard(0x283) and c:IsAbleToGrave()
end
function c28315443.setop(e,tp,eg,ep,ev,re,r,rp)
	local mt=Duel.IsPlayerAffectedByEffect(tp,59822133) and Duel.GetMZoneCount(tp)>0 and 1 or Duel.GetMZoneCount(tp)
	local st=Duel.GetSZoneCount(tp)
	local g=Duel.GetMatchingGroup(c28315443.setfilter,tp,LOCATION_HAND+LOCATION_DECK,0,nil,e,tp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)
	local sg=g:SelectSubGroup(tp,c28315443.gcheck,false,1,2,tp,mt,st)
	if not sg or #sg==0 then return end
	local res=sg:IsExists(Card.IsLocation,1,nil,LOCATION_HAND)
	local mg=sg:Filter(Card.IsType,nil,TYPE_MONSTER)
	if #mg>0 then
		sg:Sub(mg)
		Duel.SpecialSummon(mg,0,tp,tp,false,false,POS_FACEDOWN_DEFENSE)
		Duel.ConfirmCards(1-tp,mg)
	end
	Duel.SSet(tp,sg)
	if res and Duel.IsExistingMatchingCard(c28315443.tgfilter,tp,LOCATION_HAND+LOCATION_DECK,0,1,nil) and Duel.SelectYesNo(tp,aux.Stringid(28315443,2)) then
		Duel.BreakEffect()
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
		local tg=Duel.SelectMatchingCard(tp,c28315443.tgfilter,tp,LOCATION_HAND+LOCATION_DECK,0,1,1,nil)
		if #tg>0 then
			Duel.SendtoGrave(tg,REASON_EFFECT)
		end
	end
end
function c28315443.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	local ct=Duel.GetFlagEffectLabel(tp,28315443) or 0
	ct=ct|e:GetLabel()
	if ct==e:GetLabel() then
		Duel.RegisterFlagEffect(tp,28315443,RESET_PHASE+PHASE_END,0,1,ct)
	else
		Duel.SetFlagEffectLabel(tp,28315443,ct)
	end
	Duel.RaiseEvent(e:GetHandler(),EVENT_CUSTOM+28318749,e,0,0,0,0)
end
