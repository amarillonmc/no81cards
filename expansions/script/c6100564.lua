--影显装甲Φ“雷维拉特”
local s,id,o=GetID()
local LINGYI_CODE=6100542 --衡影显者-令仪
function s.initial_effect(c)
	--超量召唤：11星怪兽或者念动力族「影显」怪兽×3（必须包含水属性；受「衡影显者-令仪」适用且本回合同名卡被除外过时可用2只）
	aux.AddXyzProcedureLevelFree(c,s.mfilter,s.xyzcheck,2,3)
	c:EnableReviveLimit()
	--①：3只以上「影显」怪兽为素材时，双方回合1次，回1张除外卡到卡组底，回合内雷维拉特在场期间同种类卡不去对方墓地而除外
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetRange(LOCATION_MZONE)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e1:SetCountLimit(1)
	e1:SetCondition(s.rmcon1)
	e1:SetCost(s.rmcost1)
	e1:SetOperation(s.rmop1)
	c:RegisterEffect(e1)
	--②：除外中，每次陷阱卡的效果发动时可让1张除外卡回卡组底；本回合已回3张以上则可回额外并超量召唤
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e0:SetCode(EVENT_CHAINING)
	e0:SetRange(LOCATION_REMOVED)
	e0:SetOperation(aux.chainreg)
	c:RegisterEffect(e0)
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EVENT_CHAIN_SOLVED)
	e2:SetRange(LOCATION_REMOVED)
	e2:SetCondition(s.rmcon2)
	e2:SetOperation(s.rmop2)
	c:RegisterEffect(e2)
	--全局监听：记录本回合是否有「影显装甲Φ“雷维拉特”」被表侧除外过
	if not s.global_check then
		s.global_check=true
		local ge1=Effect.CreateEffect(c)
		ge1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		ge1:SetCode(EVENT_REMOVE)
		ge1:SetOperation(s.checkop)
		Duel.RegisterEffect(ge1,0)
	end
end
function s.rmchkfilter(c)
	return c:IsCode(id) and c:IsFaceup()
end
function s.checkop(e,tp,eg,ep,ev,re,r,rp)
	if eg:IsExists(s.rmchkfilter,1,nil) then
		Duel.RegisterFlagEffect(0,id+100000000,RESET_PHASE+PHASE_END,0,1)
	end
end
function s.mfilter(c,xyzc)
	return c:IsFaceup() and c:IsXyzType(TYPE_MONSTER)
		and (c:IsXyzLevel(xyzc,11) or (c:IsRace(RACE_PSYCHO) and c:IsSetCard(0x5615)))
end
function s.xyzcheck(g)
	if not g:IsExists(Card.IsAttribute,1,nil,ATTRIBUTE_WATER) then return false end
	if #g==3 then return true end
	if #g==2 then
		local tp=g:GetFirst():GetControler()
		return Duel.IsPlayerAffectedByEffect(tp,LINGYI_CODE) and Duel.GetFlagEffect(0,id+100000000)>0
	end
	return false
end
function s.matfilter(c)
	return c:IsSetCard(0x5615) and c:IsType(TYPE_MONSTER)
end
function s.rmcon1(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():GetOverlayGroup():FilterCount(s.matfilter,nil)>=3
end
function s.rmcost1(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsAbleToDeckAsCost,tp,LOCATION_REMOVED,0,1,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
	local tc=Duel.SelectMatchingCard(tp,Card.IsAbleToDeckAsCost,tp,LOCATION_REMOVED,0,1,1,nil):GetFirst()
	if tc:IsFacedown() then
		Duel.ConfirmCards(1-tp,tc)
	end
	e:SetLabel(tc:GetOriginalType()&(TYPE_MONSTER+TYPE_SPELL+TYPE_TRAP))
	Duel.SendtoDeck(tc,nil,SEQ_DECKBOTTOM,REASON_COST)
end
function s.rmop1(e,tp,eg,ep,ev,re,r,rp)
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_SET_AVAILABLE+EFFECT_FLAG_IGNORE_RANGE+EFFECT_FLAG_IGNORE_IMMUNE)
	e1:SetCode(EFFECT_TO_GRAVE_REDIRECT)
	e1:SetValue(LOCATION_REMOVED)
	e1:SetLabel(e:GetLabel())
	e1:SetCondition(s.rmtgcon)
	e1:SetTarget(s.rmtgtg)
	e1:SetReset(RESET_PHASE+PHASE_END)
	Duel.RegisterEffect(e1,tp)
end
function s.cfilter(c)
	return c:IsFaceup() and c:IsCode(id)
end
function s.rmtgcon(e)
	return Duel.IsExistingMatchingCard(s.cfilter,e:GetHandlerPlayer(),LOCATION_ONFIELD,0,1,nil)
end
function s.rmtgtg(e,c)
	return c:GetOwner()~=e:GetHandlerPlayer() and c:IsType(e:GetLabel()) and not c:IsType(TYPE_TOKEN)
end
function s.mfilter2(c,xyzc)
	return c:IsCanBeXyzMaterial(xyzc) and s.mfilter(c,xyzc)
end
function s.xyzfilter(c)
	return c:IsCode(KADEL_CODE or id) and c:IsXyzSummonable(nil)
end
function s.rmcon2(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsFaceup() and c:GetFlagEffect(FLAG_ID_CHAINING)>0 and re:IsActiveType(TYPE_TRAP)
		and (Duel.IsExistingMatchingCard(Card.IsAbleToDeck,tp,LOCATION_REMOVED,0,1,c)
		or (Duel.GetFlagEffect(tp,id+200000000)>=3 and c:IsAbleToExtra()))
end
function s.rmop2(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsFaceup() or not c:IsLocation(LOCATION_REMOVED) then return end
	local hinted=false
	if Duel.IsExistingMatchingCard(Card.IsAbleToDeck,tp,LOCATION_REMOVED,0,1,c)
		and Duel.SelectYesNo(tp,aux.Stringid(id,1)) then
		Duel.Hint(HINT_CARD,0,id)
		hinted=true
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
		local g=Duel.SelectMatchingCard(tp,Card.IsAbleToDeck,tp,LOCATION_REMOVED,0,1,1,c)
		if #g>0 and Duel.SendtoDeck(g,nil,SEQ_DECKBOTTOM,REASON_EFFECT)>0
			and g:GetFirst():IsLocation(LOCATION_DECK+LOCATION_EXTRA) then
			Duel.RegisterFlagEffect(tp,id+200000000,RESET_PHASE+PHASE_END,0,1)
		end
	end
	if c:IsLocation(LOCATION_REMOVED) and c:IsFaceup() and Duel.GetFlagEffect(tp,id+200000000)>=3
		and c:IsAbleToExtra() then
		if not hinted then Duel.Hint(HINT_CARD,0,id) end
		if Duel.SendtoDeck(c,nil,SEQ_DECKTOP,REASON_EFFECT)>0 and c:IsLocation(LOCATION_EXTRA)
			and Duel.IsExistingMatchingCard(s.xyzfilter,tp,LOCATION_EXTRA,0,1,nil)
			and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
			local xyz=Duel.SelectMatchingCard(tp,s.xyzfilter,tp,LOCATION_EXTRA,0,1,1,nil):GetFirst()
			if xyz then
				Duel.XyzSummon(tp,xyz,nil)
			end
		end
	end
end