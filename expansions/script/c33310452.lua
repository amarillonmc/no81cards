-- 织巢缘起 (33310452)
local s,id=GetID()
local CARD_RYOSHU=33310451
s.VHisc_WEAVENEST=true

function s.initial_effect(c)
	--①：从卡组·墓地把1只「斩烬织巢之刃 良秀」加入手卡。那之后，可以丢弃1张手卡，从卡组把那个卡名以外的1只「织巢」怪兽加入手卡
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SEARCH+CATEGORY_TOHAND)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.thtg)
	e1:SetOperation(s.thop)
	c:RegisterEffect(e1)

	--②：把墓地的这张卡除外才能发动。自己手卡·墓地1只「织巢」怪兽特殊召唤。那之后，可以让那只怪兽和场上1张卡破坏
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_DESTROY)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,id)
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(s.sstg)
	e2:SetOperation(s.ssop)
	c:RegisterEffect(e2)
end

--①：检索「斩烬织巢之刃 良秀」
function s.ryoshufilter(c)
	return c:IsCode(CARD_RYOSHU) and c:IsAbleToHand()
end

--①：检索卡名不同的「织巢」怪兽
function s.thfilter(c)
	return c:IsType(TYPE_MONSTER) and c.VHisc_WEAVENEST and not c:IsCode(CARD_RYOSHU) and c:IsAbleToHand()
end

function s.disfilter(c)
	return c:IsDiscardable(REASON_EFFECT)
end

function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.ryoshufilter,tp,LOCATION_DECK,0,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK+LOCATION_GRAVE)
end

function s.thop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g=Duel.SelectMatchingCard(tp,s.ryoshufilter,tp,LOCATION_DECK+LOCATION_GRAVE,0,1,1,nil)
	if #g==0 or Duel.SendtoHand(g,nil,REASON_EFFECT)==0 then return end
	Duel.ConfirmCards(1-tp,g)

	if not Duel.IsExistingMatchingCard(s.disfilter,tp,LOCATION_HAND,0,1,nil) then return end
	if not Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil) then return end
	if not Duel.SelectYesNo(tp,aux.Stringid(id,2)) then return end

	Duel.BreakEffect()
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DISCARD)
	if Duel.DiscardHand(tp,s.disfilter,1,1,REASON_EFFECT+REASON_DISCARD)==0 then return end

	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local sg=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
	if #sg>0 then
		Duel.SendtoHand(sg,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,sg)
	end
end

--②：可以从自己手卡·墓地特殊召唤的「织巢」怪兽
function s.ssfilter(c,e,tp)
	return c:IsType(TYPE_MONSTER) and c.VHisc_WEAVENEST
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end

--②：可以作为「场上1张卡」被破坏的卡（与被特殊召唤的怪兽不同）
function s.desfilter(c,tc)
	return c~=tc --and c:IsDestructable()
end

function s.sstg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
			and Duel.IsExistingMatchingCard(s.ssfilter,tp,LOCATION_HAND+LOCATION_GRAVE,0,1,nil,e,tp)
	end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND+LOCATION_GRAVE)
end

function s.ssop(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local g=Duel.SelectMatchingCard(tp,s.ssfilter,tp,LOCATION_HAND+LOCATION_GRAVE,0,1,1,nil,e,tp)
	if #g==0 then return end
	local tc=g:GetFirst()
	if Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)==0 then return end

	--那之后，可以选那只怪兽和场上1张卡破坏
	if not tc:IsLocation(LOCATION_MZONE) then return end
	if not Duel.IsExistingMatchingCard(s.desfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil,tc) then return end
	if not Duel.SelectYesNo(tp,aux.Stringid(id,3)) then return end

	Duel.BreakEffect()
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
	local dg=Duel.SelectMatchingCard(tp,s.desfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,1,nil,tc)
	dg:AddCard(tc)
	Duel.Destroy(dg,REASON_EFFECT)
end
