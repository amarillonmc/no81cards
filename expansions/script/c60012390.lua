--理想国之神·列加尔
local cm,m,o=GetID()
function cm.initial_effect(c)
	c:EnableCounterPermit(0x624,LOCATION_ONFIELD+LOCATION_DECK+LOCATION_HAND+LOCATION_GRAVE+LOCATION_REMOVED)
	--spsummon
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(m,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_REMOVE)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND+LOCATION_GRAVE)
	e1:SetCondition(cm.spcon)
	e1:SetTarget(cm.sptg)
	e1:SetOperation(cm.spop)
	c:RegisterEffect(e1)
	--up
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_UPDATE_ATTACK)
	e2:SetCondition(cm.upcon)
	e2:SetValue(800)
	c:RegisterEffect(e2)
	local e2b=e2:Clone()
	e2b:SetCode(EFFECT_UPDATE_DEFENSE)
	c:RegisterEffect(e2b)
	--swap
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(m,1))
	e3:SetCategory(CATEGORY_REMOVE+CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1)
	e3:SetTarget(cm.swaptg)
	e3:SetOperation(cm.swapop)
	c:RegisterEffect(e3)
	--remove
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(m,2))
	e4:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_DAMAGE)
	e4:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e4:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
	e4:SetCode(EVENT_REMOVE)
	e4:SetCondition(cm.rmcon_hf)
	e4:SetTarget(cm.rmtg)
	e4:SetOperation(cm.rmop)
	c:RegisterEffect(e4)
	local e5=e4:Clone()
	e5:SetCountLimit(1,m)
	e5:SetCondition(cm.rmcon_other)
	c:RegisterEffect(e5)
end
function cm.redirect(sc)
	local e=Effect.CreateEffect(sc)
	e:SetType(EFFECT_TYPE_SINGLE)
	e:SetCode(EFFECT_LEAVE_FIELD_REDIRECT)
	e:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e:SetValue(LOCATION_REMOVED)
	e:SetReset(RESET_EVENT+RESETS_REDIRECT)
	sc:RegisterEffect(e)
end
function cm.idfilter(c)
	return c:IsFaceup() and c:IsCode(60012388)
end
function cm.upcon(e)
	return e:GetHandler():GetCounter(0x624)>0
end
function cm.spcon(e,tp,eg,ep,ev,re,r,rp)
	return Duel.IsExistingMatchingCard(cm.idfilter,tp,LOCATION_ONFIELD+LOCATION_FZONE+LOCATION_PZONE,0,1,nil)
end
function cm.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsCanBeSpecialSummoned(e,0,tp,false,false) and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end
function cm.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	if Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)==0 then return end
	cm.redirect(c)
	local h=Duel.GetFieldGroup(tp,LOCATION_HAND,0)
	local f=Duel.GetMatchingGroup(aux.TRUE,tp,LOCATION_ONFIELD+LOCATION_FZONE+LOCATION_PZONE,LOCATION_ONFIELD+LOCATION_FZONE+LOCATION_PZONE,nil)
	if #h==0 or #f==0 or not Duel.SelectYesNo(tp,aux.Stringid(m,3)) then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
	local hg=h:Select(tp,1,1,nil)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
	local fg=f:Select(tp,1,1,nil)
	hg:Merge(fg)
	Duel.Remove(hg,POS_FACEUP,REASON_EFFECT)
end
function cm.samecode(c,code,e,tp)
	return c:IsCode(code) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function cm.rmtarget(c,e,tp)
	return c:IsAbleToRemove()
		and Duel.IsExistingMatchingCard(cm.samecode,tp,LOCATION_DECK+LOCATION_REMOVED,0,1,nil,c:GetCode(),e,tp)
end
function cm.swaptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and Duel.IsExistingMatchingCard(cm.rmtarget,tp,LOCATION_MZONE,0,1,e:GetHandler(),e,tp) end
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,tp,LOCATION_MZONE)
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK+LOCATION_REMOVED)
end
function cm.swapop(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
	local rg=Duel.SelectMatchingCard(tp,cm.rmtarget,tp,LOCATION_MZONE,0,1,1,e:GetHandler(),e,tp)
	if #rg==0 then return end
	local code=rg:GetFirst():GetCode()
	if Duel.Remove(rg,POS_FACEUP,REASON_EFFECT)==0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local sg=Duel.SelectMatchingCard(tp,cm.samecode,tp,LOCATION_DECK+LOCATION_REMOVED,0,1,1,nil,code,e,tp)
	if #sg==0 then return end
	local sc=sg:GetFirst()
	if Duel.SpecialSummon(sc,0,tp,tp,false,false,POS_FACEUP)>0 then cm.redirect(sc) end
end
function cm.from_hf(e)
	local c=e:GetHandler()
	return c:IsPreviousLocation(LOCATION_HAND+LOCATION_ONFIELD+LOCATION_FZONE+LOCATION_PZONE)
end
function cm.rmcon_hf(e,tp,eg,ep,ev,re,r,rp)
	return cm.from_hf(e)
end
function cm.rmcon_other(e,tp,eg,ep,ev,re,r,rp)
	return not cm.from_hf(e)
end
function cm.rmfilter(c,e,tp)
	return c:IsCode(60012390) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function cm.rmtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and Duel.IsExistingMatchingCard(cm.rmfilter,tp,LOCATION_DECK+LOCATION_REMOVED,0,1,nil,e,tp) end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK+LOCATION_REMOVED)
end
function cm.rmop(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local sg=Duel.SelectMatchingCard(tp,cm.rmfilter,tp,LOCATION_DECK+LOCATION_REMOVED,0,1,1,nil,e,tp)
	if #sg==0 then return end
	local sc=sg:GetFirst()
	if Duel.SpecialSummon(sc,0,tp,tp,false,false,POS_FACEUP)>0 then
		cm.redirect(sc)
		Duel.SetLP(tp,Duel.GetLP(tp)-3000)
	end
end
