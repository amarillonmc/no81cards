--俏皮设计师
local cm,m,o=GetID()
local F_CNT=m+10000000
function cm.initial_effect(c)
	c:EnableCounterPermit(0x624,LOCATION_ONFIELD+LOCATION_DECK+LOCATION_HAND+LOCATION_GRAVE+LOCATION_REMOVED)
	--hand
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(m,0))
	e1:SetCategory(CATEGORY_DRAW)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_CHAINING)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,EFFECT_COUNT_CODE_CHAIN)
	e1:SetCondition(cm.evcon)
	e1:SetTarget(cm.pbtg)
	e1:SetOperation(cm.pbop)
	c:RegisterEffect(e1)
	--up
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCode(EFFECT_UPDATE_ATTACK)
	e2:SetCondition(cm.upcon)
	e2:SetValue(800)
	c:RegisterEffect(e2)
	local e3=e2:Clone()
	e3:SetCode(EFFECT_UPDATE_DEFENSE)
	c:RegisterEffect(e3)
	local e4=e2:Clone()
	e4:SetValue(cm.upval)
	c:RegisterEffect(e4)
	local e5=e4:Clone()
	e5:SetCode(EFFECT_UPDATE_DEFENSE)
	c:RegisterEffect(e5)
	--leave
	local e6=Effect.CreateEffect(c)
	e6:SetDescription(aux.Stringid(m,1))
	e6:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e6:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e6:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
	e6:SetCode(EVENT_LEAVE_FIELD)
	e6:SetCountLimit(1,m)
	e6:SetTarget(cm.thtg)
	e6:SetOperation(cm.thop)
	c:RegisterEffect(e6)
end
function cm.evcon(e,tp,eg,ep,ev,re,r,rp)
	local rc=re:GetHandler()
	return rc and rc:IsControler(tp)
		and rc:IsOnField() and rc:IsSetCard(0xc624)
		and not re:IsHasType(EFFECT_TYPE_ACTIVATE)
end
function cm.pbtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	if cm.pbgroup(tp)==nil then Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1) end
end
function cm.pbgroup(tp)
	local hg=Duel.GetFieldGroup(tp,0,LOCATION_HAND)
	if #hg==0 then return nil end
	local ng=hg:Filter(function(c) return not c:IsPublic() end,nil)
	if #ng==0 then return nil end
	return ng
end
function cm.pbop(e,tp,eg,ep,ev,re,r,rp)
	local ng=cm.pbgroup(tp)
	if ng then
		local tc=ng:RandomSelect(tp,1):GetFirst()
		if tc then
			Duel.ConfirmCards(tp,tc)
			local pe=Effect.CreateEffect(tc)
			pe:SetType(EFFECT_TYPE_SINGLE)
			pe:SetCode(EFFECT_PUBLIC)
			pe:SetProperty(EFFECT_FLAG_CLIENT_HINT)
			pe:SetDescription(aux.Stringid(m,0))
			pe:SetReset(RESET_EVENT+RESETS_STANDARD)
			tc:RegisterEffect(pe)
			Duel.ShuffleHand(1-tp)
		end
	else
		Duel.Draw(tp,1,REASON_EFFECT)
	end
	Duel.RegisterFlagEffect(tp,F_CNT,0,0,1)
end
function cm.upcon(e)
	return e:GetHandler():GetCounter(0x624)>0
end
function cm.upval(e,c)
	return Duel.GetFlagEffect(e:GetHandlerPlayer(),F_CNT)*400
end
function cm.thfilter(c)
	return c:IsLevelBelow(2) and c:IsType(TYPE_MONSTER) and c:IsCanAddCounter(0x624,1)
		and c:IsAbleToHand()
end
function cm.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(cm.thfilter,tp,LOCATION_DECK+LOCATION_GRAVE,0,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK+LOCATION_GRAVE)
end
function cm.thop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g=Duel.SelectMatchingCard(tp,cm.thfilter,tp,LOCATION_DECK+LOCATION_GRAVE,0,1,1,nil)
	if #g>0 then
		Duel.SendtoHand(g,tp,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,g)
	end
end
