local m=15006394
local cm=_G["c"..m]
cm.name="滑行的荒芜"
function cm.initial_effect(c)
	--xyz summon
	aux.AddXyzProcedure(c,aux.FilterBoolFunction(Card.IsSetCard,0x6f45),10,2,nil,nil,99)
	c:EnableReviveLimit()
	--
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetCode(EFFECT_MAX_MZONE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetTargetRange(1,1)
	e1:SetCondition(cm.mcon)
	e1:SetValue(cm.mvalue)
	c:RegisterEffect(e1)
	--mark
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(15006394)
	e2:SetRange(LOCATION_MZONE)
	e2:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e2:SetTargetRange(1,1)
	e2:SetCondition(cm.mcon)
	e2:SetLabel(cm.mvalue)
	c:RegisterEffect(e2)

	if not cm.global_check then
		cm.global_check=true
		--adjust
		local ge1=Effect.CreateEffect(c)
		ge1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		ge1:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
		ge1:SetCode(EVENT_ADJUST)
		ge1:SetOperation(cm.adjustop)
		Duel.RegisterEffect(ge1,0)
	end
end
function cm.mcon(e)
	local c=e:GetHandler()
	return c:GetOverlayCount()<=3
end
function cm.mvalue(e,fp,rp,r)
	local c=e:GetHandler()
	if r~=LOCATION_REASON_TOFIELD then return 5 end
	return 4-c:GetOverlayCount()
end
function cm.adjustop(e,tp,eg,ep,ev,re,r,rp)
	if not Duel.IsPlayerAffectedByEffect(0,15006394) then return end
	local x=5
	if Duel.IsPlayerAffectedByEffect(0,15006394) then
		for _,i in ipairs{Duel.IsPlayerAffectedByEffect(0,15006394)} do
			local ct=4-i:GetHandler():GetOverlayCount()
			if ct<x then x=ct end
		end
	end
	local phase=Duel.GetCurrentPhase()
	if (phase==PHASE_DAMAGE and not Duel.IsDamageCalculated()) or phase==PHASE_DAMAGE_CAL then return end
	local g0=Duel.GetMatchingGroup(nil,0,LOCATION_MZONE,0,nil)
	local g1=Duel.GetMatchingGroup(nil,1,LOCATION_MZONE,0,nil)
	local sg=Group.CreateGroup()
	if g0:GetCount()>x then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
		local sg0=g0:SelectSubGroup(0,aux.TRUE,false,#g0-x,#g0-x)
		if sg0:GetCount()>0 then
			sg:Merge(sg0)
		end
	end
	if g1:GetCount()>x then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
		local sg1=g1:SelectSubGroup(1,aux.TRUE,false,#g1-x,#g1-x)
		if sg1:GetCount()>0 then
			sg:Merge(sg1)
		end
	end
	if sg:GetCount()>0 then
		Duel.SendtoGrave(sg,REASON_RULE)
		Duel.Readjust()
	end
end