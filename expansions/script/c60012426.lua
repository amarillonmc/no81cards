--工坊搬迁
Duel.LoadScript("c60001511.lua")
local cm,m,o=GetID()
function cm.initial_effect(c)
	--activate
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(m,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetLabel(2)
	e1:SetCost(byd.EarthRite)
	e1:SetTarget(cm.spctg)
	e1:SetOperation(cm.spcop)
	c:RegisterEffect(e1)
	--place
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(m,1))
	e2:SetCategory(CATEGORY_COUNTER)
	e2:SetType(EFFECT_TYPE_ACTIVATE)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetTarget(cm.pltg)
	e2:SetOperation(cm.plop)
	c:RegisterEffect(e2)
end
function cm.spfilter(c,e,tp)
	return c:IsLevelAbove(1) and c:IsAttribute(ATTRIBUTE_EARTH) and c:IsCanAddCounter(0x624,1) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function cm.spctg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return false end
		local mg=Duel.GetMatchingGroup(cm.spfilter,tp,LOCATION_DECK+LOCATION_GRAVE,0,nil,e,tp)
		return mg:CheckWithSumEqual(Card.GetLevel,4,1,99)
	end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK+LOCATION_GRAVE)
end
function cm.spcop(e,tp,eg,ep,ev,re,r,rp)
	local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
	if ft<=0 then return end
	local mg=Duel.GetMatchingGroup(cm.spfilter,tp,LOCATION_DECK+LOCATION_GRAVE,0,nil,e,tp)
	if not mg:CheckWithSumEqual(Card.GetLevel,4,1,ft) then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local sg=mg:SelectWithSumEqual(tp,Card.GetLevel,4,1,ft)
	if not sg or #sg==0 then return end
	Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP)
end
function cm.plfilter(c)
	return c:IsCode(60012048) and c:IsFaceup() and c:IsCanAddCounter(0x62c,3)
end
function cm.pltg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(cm.plfilter,tp,LOCATION_ONFIELD,0,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_COUNTER,nil,3,tp,0x62c)
end
function cm.plop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_COUNTER)
	local tc=Duel.SelectMatchingCard(tp,cm.plfilter,tp,LOCATION_ONFIELD,0,1,1,nil):GetFirst()
	if tc then tc:AddCounter(0x62c,3) end
end
