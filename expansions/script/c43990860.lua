--混沌终焉龙 超越混沌的开辟者
function c43990860.initial_effect(c)
	--synchro summon
	aux.AddSynchroProcedure(c,nil,c43990860.matfilter,1,1)
	c:EnableReviveLimit()
	--spsummon
	local e0=Effect.CreateEffect(c)
	e0:SetDescription(aux.Stringid(43990860,3))
	e0:SetType(EFFECT_TYPE_FIELD)
	e0:SetCode(EFFECT_SPSUMMON_PROC)
	e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e0:SetRange(LOCATION_EXTRA)
	e0:SetCountLimit(1,43990860+EFFECT_COUNT_CODE_OATH)
	e0:SetCondition(c43990860.sprcon)
	e0:SetTarget(c43990860.sprtg)
	e0:SetOperation(c43990860.sprop)
	c:RegisterEffect(e0)
	--to deck
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(43990860,0))
	e1:SetCategory(CATEGORY_TODECK+CATEGORY_DESTROY)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1)
	e1:SetTarget(c43990860.tdtg)
	e1:SetOperation(c43990860.tdop)
	c:RegisterEffect(e1)
	--to hand
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(43990860,1))
	e2:SetCategory(CATEGORY_TOHAND)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_LEAVE_FIELD)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCountLimit(1,43990860)
	e2:SetCondition(c43990860.thcon)
	e2:SetCost(c43990860.thcost)
	e2:SetTarget(c43990860.thtg)
	e2:SetOperation(c43990860.thop)
	c:RegisterEffect(e2)
end
function c43990860.matfilter(c,sc)
	return c:IsAttribute(ATTRIBUTE_DARK) and c:IsLevel(8) and c:IsType(TYPE_SYNCHRO)--c:GetSynchroLevel(sc)
end
function c43990860.sprfilter(c)
	return c:IsAttribute(ATTRIBUTE_LIGHT+ATTRIBUTE_DARK) and c:IsLevelAbove(1) and c:IsAbleToDeckOrExtraAsCost() and c:IsFaceupEx()
end
function c43990860.cfilter(c,mg)
	if not c:IsCode(3040496) then return false end
	local lv=24-c:GetLevel()
	local g=mg:Clone()
	g:RemoveCard(c)
	return c:IsLevelBelow(24) and (lv==0 or g:CheckWithSumEqual(Card.GetLevel,lv,1,#g))
end
function c43990860.gcheck(mg,tp,sc)
	return mg:IsExists(Card.IsCode,1,nil,3040496) and mg:GetSum(Card.GetLevel)==24
end
function c43990860.sprcon(e,c)
	if c==nil then return true end
	local tp=c:GetOwner()
	local mg=Duel.GetMatchingGroup(c43990860.sprfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,nil)
	return mg:IsExists(c43990860.cfilter,1,nil,mg) and Duel.GetLocationCountFromEx(tp,tp,nil,c)>0
end
function c43990860.sprtg(e,tp,eg,ep,ev,re,r,rp,chk,c)
	local mg=Duel.GetMatchingGroup(c43990860.sprfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,nil)
	--
	local cg=mg:Filter(tp,c43990860.cfilter,1,1,nil,mg)
	local tc=cg:GetFirst()
	if #cg>1 then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
		tc=cg:Select(tp,1,1,nil):GetFirst()
	end
	local lv=24-tc:GetLevel()
	mg:RemoveCard(tc)
	--
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
	local sg=mg:SelectWithSumEqual(tp,Card.GetLevel,lv,1,#mg)
	sg:AddCard(tc)
	if sg then
		sg:KeepAlive()
		e:SetLabelObject(sg)
		return true
	else return false end
end
function c43990860.sprop(e,tp,eg,ep,ev,re,r,rp,c)
	local mg=e:GetLabelObject()
	Duel.SendtoDeck(mg,nil,SEQ_DECKSHUFFLE,REASON_COST+REASON_MATERIAL)
	mg:DeleteGroup()
end
function c43990860.tdtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsAbleToDeck,tp,0x30,0x30,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,1,PLAYER_ALL,LOCATION_GRAVE+LOCATION_REMOVED)
end
function c43990860.tdop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
	local tg=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(Card.IsAbleToDeck),tp,0x30,0x30,1,5,nil)
	if #tg>0 then
		Duel.HintSelection(tg)
		Duel.SendtoDeck(tg,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
		local ct=Duel.GetOperatedGroup():FilterCount(Card.IsAttribute,nil,ATTRIBUTE_LIGHT+ATTRIBUTE_DARK)
		local g=Duel.GetMatchingGroup(nil,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,nil)
		if ct==0 or #g==0 or not Duel.SelectYesNo(tp,aux.Stringid(43990860,2)) then return end
		Duel.BreakEffect()
		if #g>1 then
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
			g=g:Select(tp,1,ct,nil)
		end
		Duel.HintSelection(g)
		Duel.Destroy(g,REASON_EFFECT)
	end
end
function c43990860.thcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsPreviousControler(tp) and c:GetReasonPlayer()==1-tp--c:IsSummonType(SUMMON_TYPE_SYNCHRO) and c:IsPreviousLocation(LOCATION_MZONE)
end
function c43990860.thcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToExtraAsCost() end
	Duel.HintSelection(Group.FromCards(e:GetHandler()))
	Duel.SendtoDeck(e:GetHandler(),nil,SEQ_DECKTOP,REASON_COST)
end
function c43990860.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	local g=Duel.GetMatchingGroup(Card.IsAbleToHand,tp,LOCATION_GRAVE,0,nil)
	if chk==0 then return g:CheckSubGroup(aux.gfcheck,2,2,Card.IsAttribute,ATTRIBUTE_LIGHT,ATTRIBUTE_DARK) end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,2,tp,LOCATION_GRAVE)
end
function c43990860.thop(e,tp,eg,ep,ev,re,r,rp)
	local g=Duel.GetMatchingGroup(aux.NecroValleyFilter(Card.IsAbleToHand),tp,LOCATION_GRAVE,0,nil)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local tg=g:SelectSubGroup(tp,aux.gfcheck,false,2,2,Card.IsAttribute,ATTRIBUTE_LIGHT,ATTRIBUTE_DARK)
	if #tg==0 then return end
	Duel.HintSelection(tg)
	Duel.SendtoHand(tg,nil,REASON_EFFECT)
end
