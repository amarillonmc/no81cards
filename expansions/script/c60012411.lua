--鸟兽述怀
local cm,m,o=GetID()
function cm.initial_effect(c)
	--activate
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_ACTIVATE)
	e0:SetCode(EVENT_FREE_CHAIN)
	e0:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e0:SetTarget(cm.spcon)
	e0:SetOperation(cm.spop)
	c:RegisterEffect(e0)
	--synchro
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(m,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetRange(LOCATION_SZONE)
	e1:SetCountLimit(1)
	e1:SetTarget(cm.syntg)
	e1:SetOperation(cm.synop)
	c:RegisterEffect(e1)
end
function cm.tunfilter(c,e,tp)
	return c:IsLevel(1) and c:IsAttribute(ATTRIBUTE_EARTH) and c:IsType(TYPE_TUNER)
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function cm.spcon(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and Duel.IsExistingMatchingCard(cm.tunfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE)
end
function cm.spop(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local tc=Duel.SelectMatchingCard(tp,cm.tunfilter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp):GetFirst()
	if tc then Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP) end
end
function cm.synfilter(c,e,tp)
	if not c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_SYNCHRO,tp,false,false) then return false end
	local mg=Auxiliary.GetSynMaterials(tp,c)
	if not mg:IsExists(Card.IsRace,1,nil,RACE_BEAST) then return false end
	return mg:CheckWithSumEqual(Card.GetSynchroLevel,c:GetLevel(),2,99,c)
end
function cm.syntg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(cm.synfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp) end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
function cm.synop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local sc=Duel.SelectMatchingCard(tp,cm.synfilter,tp,LOCATION_EXTRA,0,1,1,nil,e,tp):GetFirst()
	if not sc then return end
	local mg=Auxiliary.GetSynMaterials(tp,sc)
	if not mg:IsExists(Card.IsRace,1,nil,RACE_BEAST) then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SMATERIAL)
	local tc=mg:FilterSelect(tp,Card.IsRace,1,1,nil,RACE_BEAST):GetFirst()
	if not tc then return end
	local sg=Group.FromCards(tc)
	mg:RemoveCard(tc)
	local rest=sc:GetLevel()-tc:GetSynchroLevel(sc)
	if rest>0 then
		local sg2=mg:SelectWithSumEqual(tp,Card.GetSynchroLevel,rest,1,99,sc)
		if not sg2 then return end
		sg:Merge(sg2)
	end
	if sg:GetCount()<2 then return end
	Duel.SynchroSummon(tp,sc,nil,sg)
end
