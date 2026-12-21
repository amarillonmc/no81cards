local m=15006395
local cm=_G["c"..m]
cm.name="北方的众祸"
function cm.initial_effect(c)
	--xyz summon
	aux.AddXyzProcedure(c,aux.FilterBoolFunction(Card.IsSetCard,0x6f45),10,2,nil,nil,99)
	c:EnableReviveLimit()
	--
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD)
	e3:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e3:SetCode(EFFECT_MAX_SZONE)
	e3:SetRange(LOCATION_MZONE)
	e3:SetTargetRange(1,1)
	e3:SetCondition(cm.scon)
	e3:SetValue(cm.svalue)
	c:RegisterEffect(e3)
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_FIELD)
	e4:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e4:SetCode(EFFECT_CANNOT_ACTIVATE)
	e4:SetRange(LOCATION_MZONE)
	e4:SetTargetRange(1,1)
	e4:SetCondition(cm.scon)
	e4:SetValue(cm.aclimit)
	c:RegisterEffect(e4)
	local e5=Effect.CreateEffect(c)
	e5:SetType(EFFECT_TYPE_FIELD)
	e5:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e5:SetCode(EFFECT_CANNOT_SSET)
	e5:SetRange(LOCATION_MZONE)
	e5:SetTargetRange(1,1)
	e5:SetCondition(cm.scon)
	e5:SetTarget(cm.setlimit)
	c:RegisterEffect(e5)
	--mark
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_FIELD)
	e0:SetCode(15006395)
	e0:SetRange(LOCATION_MZONE)
	e0:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e0:SetTargetRange(1,1)
	e0:SetCondition(cm.scon)
	e0:SetLabel(cm.svalue)
	c:RegisterEffect(e0)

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
function cm.scon(e)
	local c=e:GetHandler()
	return c:GetOverlayCount()<=3
end
function cm.svalue(e,fp,rp,r)
	local c=e:GetHandler()
	if r~=LOCATION_REASON_TOFIELD then return 5 end
	local ct=4-c:GetOverlayCount()
	for i=5,7 do
		if Duel.GetFieldCard(fp,LOCATION_SZONE,i) then
			ct=ct-1
			if ct<0 then ct=0 end
		end
	end
	return ct
end
function cm.aclimit(e,re,tp)
	local c=e:GetHandler()
	if not re:IsHasType(EFFECT_TYPE_ACTIVATE) then return false end
	if re:IsActiveType(TYPE_FIELD) then
		return not Duel.GetFieldCard(tp,LOCATION_FZONE,0) and Duel.GetFieldGroupCount(tp,LOCATION_SZONE,0)>=4-c:GetOverlayCount()
	elseif re:IsActiveType(TYPE_PENDULUM) then
		return Duel.GetFieldGroupCount(tp,LOCATION_SZONE,0)>=4-c:GetOverlayCount()
	end
	return false
end
function cm.setlimit(e,c,tp)
	local c=e:GetHandler()
	return c:IsType(TYPE_FIELD) and not Duel.GetFieldCard(tp,LOCATION_FZONE,0) and Duel.GetFieldGroupCount(tp,LOCATION_SZONE,0)>=4-c:GetOverlayCount()
end
function cm.adjustop(e,tp,eg,ep,ev,re,r,rp)
	if not Duel.IsPlayerAffectedByEffect(0,15006395) then return end
	local x=5
	if Duel.IsPlayerAffectedByEffect(0,15006395) then
		for _,i in ipairs{Duel.IsPlayerAffectedByEffect(0,15006395)} do
			local ct=4-i:GetHandler():GetOverlayCount()
			if ct<x then x=ct end
		end
	end
	local phase=Duel.GetCurrentPhase()
	if (phase==PHASE_DAMAGE and not Duel.IsDamageCalculated()) or phase==PHASE_DAMAGE_CAL then return end
	local g0=Duel.GetMatchingGroup(nil,0,LOCATION_SZONE,0,nil)
	local g1=Duel.GetMatchingGroup(nil,1,LOCATION_SZONE,0,nil)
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