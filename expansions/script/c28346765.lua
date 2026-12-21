--闪耀的支援者 制作人
function c28346765.initial_effect(c)
	--link summon
	--c:SetUniqueOnField(1,0,28346765)
	aux.AddLinkProcedure(c,c28346765.matfilter,1,1)
	c:EnableReviveLimit()
	--[[--set
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SSET)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,28346765)
	--e1:SetCondition(c28346765.setcon)
	e1:SetCost(c28346765.cost)
	e1:SetTarget(c28346765.settg)
	e1:SetOperation(c28346765.setop)
	c:RegisterEffect(e1)]]
	--babel
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(28346765)
	e1:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetTargetRange(LOCATION_HAND,0)
	e1:SetTarget(aux.TargetBoolFunction(Card.IsOriginalSetCard,0x283))
	c:RegisterEffect(e1)
	--copy
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,28346765)
	e2:SetCost(c28346765.cpcost)
	e2:SetTarget(c28346765.cptg)
	e2:SetOperation(c28346765.cpop)
	c:RegisterEffect(e2)
end
function c28346765.matfilter(c)
	return c:IsLinkRace(RACE_FAIRY) and c:IsSummonLocation(LOCATION_HAND) and c:IsSummonType(SUMMON_TYPE_SPECIAL)
end
function c28346765.tgfilter(c)
	return c:IsSetCard(0x283) and c:IsAbleToGraveAsCost()
end
function c28346765.gcheck(g,e,tp,eg,ep,ev,re,r,rp)
	return g:IsExists(c28346765.cpfilter,1,nil,e,tp,eg,ep,ev,re,r,rp,g) and g:GetClassCount(Card.GetLocation)==2
end
function c28346765.cpfilter(c,e,tp,eg,ep,ev,re,r,rp,g)
	local te=c:CheckActivateEffect(false,true,false)
	return c:GetType()==TYPE_SPELL and te~=nil and te:GetTarget()(e,tp,eg,ep,ev,re,r,rp,0,nil,g)
end
function c28346765.cpcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local g=Duel.GetMatchingGroup(c28346765.tgfilter,tp,LOCATION_HAND+LOCATION_DECK,0,nil)
	if chk==0 then return g:CheckSubGroup(c28346765.gcheck,2,2,e,tp,eg,ep,ev,re,r,rp) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
	local tg=g:SelectSubGroup(tp,c28346765.gcheck,false,2,2,e,tp,eg,ep,ev,re,r,rp)
	Duel.SendtoGrave(tg,REASON_COST)
	--
	local cg=tg:Filter(c28346765.cpfilter,nil,e,tp,eg,ep,ev,re,r,rp,tg)
	if #cg>1 then
		Duel.Hint(HINT_SELECTMSG,tp,aux.Stringid(28346765,2))
		cg=cg:Select(tp,1,1,nil)
	end
	Duel.HintSelection(cg)
	--
	local te=cg:GetFirst():CheckActivateEffect(true,true,false)
	e:SetLabelObject(te)
end
function c28346765.cptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end--e:IsCostChecked()
	local te=e:GetLabelObject()
	e:SetProperty(te:GetProperty())
	e:SetLabel(te:GetLabel())
	e:SetLabelObject(te:GetLabelObject())
	local tg=te:GetTarget()
	if tg then tg(e,tp,eg,ep,ev,re,r,rp,1) end
	te:SetLabel(e:GetLabel())
	te:SetLabelObject(e:GetLabelObject())
	e:SetLabelObject(te)
	Duel.ClearOperationInfo(0)
end
function c28346765.cpop(e,tp,eg,ep,ev,re,r,rp)
	local te=e:GetLabelObject()
	if not te then return end
	local op=te:GetOperation()
	if op then op(e,tp,eg,ep,ev,re,r,rp) end
end
function c28346765.setfilter(c)
	return c:IsSetCard(0x283) and c:GetType()==TYPE_SPELL and c:IsSSetable()--c:IsCode(28381214,28323723)
end
function c28346765.settg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(c28346765.setfilter,tp,LOCATION_DECK,0,1,nil) end
end
function c28346765.setop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)
	local sc=Duel.SelectMatchingCard(tp,c28346765.setfilter,tp,LOCATION_DECK,0,1,1,nil):GetFirst()
	if sc then Duel.SSet(tp,sc) end
end
