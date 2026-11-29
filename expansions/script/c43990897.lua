--汐宫希音
function c43990897.initial_effect(c)
	aux.AddCodeList(c,43990899)
	--fusion summon
	aux.AddFusionProcFunRep(c,c43990897.ffilter,2,true)
	c:EnableReviveLimit()
	--spsummon
	local se0=Effect.CreateEffect(c)
	se0:SetType(EFFECT_TYPE_FIELD)
	se0:SetCode(EFFECT_SPSUMMON_PROC)
	se0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	se0:SetRange(LOCATION_EXTRA)
	--se0:SetValue(SUMMON_TYPE_FUSION)
	se0:SetCondition(c43990897.sprcon)
	se0:SetTarget(c43990897.sprtg)
	se0:SetOperation(c43990897.sprop)
	c:RegisterEffect(se0)
	--splimit
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetCode(EFFECT_SPSUMMON_CONDITION)
	e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e0:SetValue(c43990897.splimit)
	c:RegisterEffect(e0)
	--to hand
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(43990897,0))
	e1:SetCategory(CATEGORY_SEARCH+CATEGORY_TOHAND)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCondition(c43990897.thcon)
	e1:SetTarget(c43990897.thtg)
	e1:SetOperation(c43990897.thop)
	c:RegisterEffect(e1)
	--destroy
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(43990897,1))
	e2:SetCategory(CATEGORY_DESTROY)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_CHAINING)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1)
	e2:SetCondition(c43990897.descon)
	e2:SetTarget(c43990897.destg)
	e2:SetOperation(c43990897.desop)
	c:RegisterEffect(e2)
end
function c43990897.ffilter(c)
	return aux.IsCodeListed(c,43990899)
end
function c43990897.matfilter(c)
	return aux.IsCodeListed(c,43990899) and c:IsAbleToGraveAsCost() and c:IsCanBeFusionMaterial() and c:GetFlagEffect(43990893)==0
end
function c43990897.gcheck(mg,tp,fc)
	return Duel.GetLocationCountFromEx(tp,tp,mg,fc)>0
end
function c43990897.sprcon(e,c)
	if c==nil then return true end
	local tp=c:GetOwner()
	local mg=Duel.GetMatchingGroup(c43990897.matfilter,tp,LOCATION_HAND+LOCATION_ONFIELD,0,nil)
	return mg:CheckSubGroup(c43990897.gcheck,2,2,tp,c)
end
function c43990897.sprtg(e,tp,eg,ep,ev,re,r,rp,chk,c)
	local mg=Duel.GetMatchingGroup(c43990897.matfilter,tp,LOCATION_HAND+LOCATION_ONFIELD,0,nil)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
	local sg=mg:SelectSubGroup(tp,c43990897.gcheck,true,2,2,tp,c)
	if sg then
		sg:KeepAlive()
		e:SetLabelObject(sg)
		return true
	else return false end
end
function c43990897.sprop(e,tp,eg,ep,ev,re,r,rp,c)
	local mg=e:GetLabelObject()
	Duel.SendtoGrave(mg,REASON_SPSUMMON)
	mg:DeleteGroup()
end
function c43990897.splimit(e,se,sp,st)
	return not e:GetHandler():IsLocation(LOCATION_EXTRA) or aux.fuslimit(e,se,sp,st)
end
function c43990897.thcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():GetSequence()>4
end
function c43990897.thfilter(c)
	return aux.IsCodeListed(c,43990899) and c:IsAbleToHand()
end
function c43990897.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(c43990897.thfilter,tp,LOCATION_DECK,0,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
function c43990897.thop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g=Duel.SelectMatchingCard(tp,c43990897.thfilter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,g)
	end
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetTargetRange(1,0)
	e1:SetTarget(c43990897.flimit)
	e1:SetReset(RESET_PHASE+PHASE_END)
	Duel.RegisterEffect(e1,tp)
end
function c43990897.flimit(e,c,sump,sumtype,sumpos,targetp,se)
	return c:IsType(TYPE_FUSION) and c:IsLocation(LOCATION_EXTRA)
end
function c43990897.descon(e,tp,eg,ep,ev,re,r,rp)
	return rp==1-tp
end
function c43990897.desfilter(c)
	return aux.IsCodeListed(c,43990899) and c:IsFaceup()
end
function c43990897.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	local rc=re:GetHandler()
	local g=Duel.GetMatchingGroup(c43990897.desfilter,tp,LOCATION_ONFIELD,0,nil)
	if chk==0 then return rc:IsRelateToEffect(re) and #g>0 end
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,rc,1,0,0)
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
end
function c43990897.desop(e,tp,eg,ep,ev,re,r,rp)
	local rc=re:GetHandler()
	local g=Duel.GetMatchingGroup(c43990897.desfilter,tp,LOCATION_ONFIELD,0,nil)
	if not rc:IsRelateToEffect(re) or #g==0 then return end
	if #g>1 then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
		g=g:Select(tp,1,1,nil)
	end
	Duel.HintSelection(g)
	g:AddCard(rc)
	Duel.Destroy(g,REASON_EFFECT)
end
