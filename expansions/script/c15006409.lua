local m=15006409
local cm=_G["c"..m]
cm.name="阿赞孔的死狱"
function cm.initial_effect(c)
	--activate
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(m,0))
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_CHAINING)
	e1:SetCountLimit(1,m+EFFECT_COUNT_CODE_OATH)
	e1:SetCondition(cm.condition)
	e1:SetTarget(cm.target)
	e1:SetOperation(cm.activate)
	c:RegisterEffect(e1)
end
function cm.confilter(c)
	return c:IsFaceup() and c:IsSetCard(0x6f45)
end
function cm.con2filter(c)
	return c:IsFaceup() and (c:IsCode(15006394) or c:IsCode(15006395))
end
function cm.condition(e,tp,eg,ep,ev,re,r,rp)
	return ep==1-tp
		and Duel.IsExistingMatchingCard(cm.confilter,tp,LOCATION_MZONE,0,1,nil)
end
function cm.matfilter(c,tp)
	return Duel.IsExistingMatchingCard(cm.matxfilter,tp,LOCATION_DECK+LOCATION_GRAVE,0,1,nil) and c:IsType(TYPE_XYZ)
end
function cm.matxfilter(c)
	return c:IsType(TYPE_MONSTER) and c:IsCanOverlay() and c:IsSetCard(0x6f45)
end
function cm.target(e,tp,eg,ep,ev,re,r,rp,chk)
	local rc=re:GetHandler()
	local b1=Duel.IsChainNegatable(ev)
	local b2=Duel.IsExistingMatchingCard(cm.matfilter,tp,LOCATION_MZONE,0,1,nil,tp)
	local b3=Duel.IsExistingMatchingCard(cm.con2filter,tp,LOCATION_ONFIELD,0,1,nil)
	if chk==0 then return b1 or b2 end
	local op=0
	if b1 and b2 then
		if b3 then
			op=Duel.SelectOption(tp,aux.Stringid(m,1),aux.Stringid(m,2),aux.Stringid(m,3))
		else
			op=Duel.SelectOption(tp,aux.Stringid(m,1),aux.Stringid(m,2))
		end
	elseif b1 then
		op=Duel.SelectOption(tp,aux.Stringid(m,1))
	else
		op=Duel.SelectOption(tp,aux.Stringid(m,2))+1
	end
	e:SetLabel(op)
	if op==0 or op==2 then
		e:SetCategory(CATEGORY_NEGATE+CATEGORY_DESTROY)
		if rc:IsRelateToEffect(re) then
			Duel.SetOperationInfo(0,CATEGORY_DESTROY,eg,1,0,0)
		end
	end
end
function cm.activate(e,tp,eg,ep,ev,re,r,rp)
	local op=e:GetLabel()
	if op==0 or op==2 then
		if Duel.NegateActivation(ev) and re:GetHandler():IsRelateToEffect(re) then
			Duel.Destroy(eg,REASON_EFFECT)
		end
	end
	if op==1 or op==2 then
		local g=Duel.GetMatchingGroup(aux.NecroValleyFilter(cm.matxfilter),tp,LOCATION_DECK+LOCATION_GRAVE,0,nil)
		if g:GetCount()>0 then
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)
			local tcg=Duel.SelectMatchingCard(tp,cm.matfilter,tp,LOCATION_MZONE,0,1,1,nil,tp)
			if #tcg>0 then
				Duel.HintSelection(tcg)
				local tc=tcg:GetFirst()
				Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_XMATERIAL)
				local tg=g:Select(tp,1,1,nil)
				local ttc=tg:GetFirst()
				if ttc and not tc:IsImmuneToEffect(e) then
					local og=ttc:GetOverlayGroup()
					if og:GetCount()>0 then
						Duel.SendtoGrave(og,REASON_RULE)
					end
					Duel.Overlay(tc,ttc)
				end
			end
		end
	end
end