--异种 蛟
function c98500150.initial_effect(c)
	--xyz summon
	aux.AddXyzProcedure(c,nil,10,4)
	aux.AddXyzProcedureLevelFree(c,c98500150.mfilter,nil,3,3)
	--spsummon limit
	local e0=Effect.CreateEffect(c)
	e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetCode(EFFECT_SPSUMMON_CONDITION)
	e0:SetValue(aux.xyzlimit)
	c:RegisterEffect(e0)
	--be target
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(98500150,2))
	e1:SetCategory(CATEGORY_POSITION)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_CHAINING)
	e1:SetProperty(EFFECT_FLAG_SET_AVAILABLE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,98500150)
	e1:SetCondition(c98500150.condition)
	e1:SetCost(c98500150.cost)
	e1:SetTarget(c98500150.target)
	e1:SetOperation(c98500150.operation)
	c:RegisterEffect(e1)
	--flip flag
	local efa=Effect.CreateEffect(c)
	efa:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	efa:SetCode(EVENT_FLIP)
	efa:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	efa:SetOperation(c98500150.flipop)
	c:RegisterEffect(efa)
	--gain original effects of xyz materials
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(98500150,3))
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EVENT_ADJUST)
	e2:SetRange(LOCATION_MZONE)
	e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e2:SetCondition(c98500150.copcon)
	e2:SetOperation(c98500150.copop)
	c:RegisterEffect(e2)
	--turn set
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(98500150,4))
	e3:SetCategory(CATEGORY_POSITION+EFFECT_FLAG_CARD_TARGET)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_FREE_CHAIN)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1,98500152)
	e3:SetCost(c98500150.cost2)
	e3:SetTarget(c98500150.postg)
	e3:SetOperation(c98500150.posop)
	c:RegisterEffect(e3)
end
function c98500150.mfilter(c)
	return c:IsType(TYPE_FLIP)
end
function c98500150.condition(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsFacedown()
end
function c98500150.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end 
	local op=Duel.SelectOption(tp,aux.Stringid(98500150,9),aux.Stringid(98500150,10))
	if op==0 then
		Duel.ChangePosition(e:GetHandler(),POS_FACEUP_ATTACK)
	else
		Duel.ChangePosition(e:GetHandler(),POS_FACEUP_DEFENSE)
	end
end
function c98500150.filter(c)
	return c:IsPosition(POS_FACEDOWN)
end
function c98500150.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(c98500150.filter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil) or Duel.IsExistingMatchingCard(c98500150.filter,tp,0,LOCATION_EXTRA,1,nil) end
	local b1=Duel.IsExistingMatchingCard(c98500150.filter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil)
	local b2=Duel.IsExistingMatchingCard(c98500150.filter,tp,0,LOCATION_EXTRA,1,nil)
   local op=aux.SelectFromOptions(tp,
		{b1,aux.Stringid(98500150,6)},
		{b2,aux.Stringid(98500150,7)})
	e:SetLabel(op)
end
function c98500150.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local op=e:GetLabel()
	if op==1 then
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g=Duel.SelectMatchingCard(tp,c98500150.filter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
	if g:GetCount()>0 then
		Duel.Overlay(c,g)
	end
	elseif op==2 then
	local g=Duel.GetMatchingGroup(c98500150.filter,tp,0,LOCATION_EXTRA,nil)
	if g:GetCount()>0 then
	local sg=g:RandomSelect(tp,1)
		Duel.Overlay(c,sg)
	end
   end
end
function c98500150.flipop(e,tp,eg,ep,ev,re,r,rp)
	e:GetHandler():RegisterFlagEffect(98500150,RESET_EVENT+RESETS_STANDARD,0,1)
end
function c98500150.copfilter(c)
	return c:IsType(TYPE_EFFECT)
end
function c98500150.copcon(e)
	local c=e:GetHandler()
	return c:IsFaceup() and c:GetFlagEffect(98500150)>0
end
function c98500150.copop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	c98500150.copied=c98500150.copied or {}
	local rec=c98500150.copied[c]
	if not rec then
		rec={}
		c98500150.copied[c]=rec
	end
	local g=c:GetOverlayGroup():Filter(c98500150.copfilter,nil)
	local cur={}
	local tc=g:GetFirst()
	while tc do
		local code=tc:GetOriginalCode()
		cur[code]=true
		if not rec[code] then
			rec[code]=c:CopyEffect(code,RESET_EVENT+RESETS_STANDARD,1)
		end
		tc=g:GetNext()
	end
	for code,cid in pairs(rec) do
		if not cur[code] then
			c:ResetEffect(cid,RESET_COPY)
			rec[code]=nil
		end
	end
end
function c98500150.cost2(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():CheckRemoveOverlayCard(tp,1,REASON_COST) end
	e:GetHandler():RemoveOverlayCard(tp,1,1,REASON_COST)
end
function c98500150.posfilter(c)
	return c:IsFaceup() and c:IsCanTurnSet()
end
function c98500150.postg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and c98500150.posfilter(chkc) end
	if chk==0 then return Duel.IsExistingTarget(c98500150.posfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_POSCHANGE)
	local g=Duel.SelectTarget(tp,c98500150.posfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
	Duel.SetOperationInfo(0,CATEGORY_POSITION,g,1,0,0)
end
function c98500150.posop(e,tp,eg,ep,ev,re,r,rp)
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		if Duel.ChangePosition(tc,POS_FACEDOWN_DEFENSE)~=0 and tc:GetControler()==1-tp then
			local c=e:GetHandler()
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_CANNOT_CHANGE_POSITION)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD)
			tc:RegisterEffect(e1)
			end
				Duel.BreakEffect()
			   if Duel.SelectYesNo(tp,aux.Stringid(98500150,5)) then
				Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_POSCHANGE)
				local tc2=Duel.SelectMatchingCard(tp,c98500150.posfilter,tp,LOCATION_MZONE,0,1,1,nil):GetFirst()
				Duel.ChangePosition(tc2,POS_FACEDOWN_DEFENSE)
			end
		end
	end