--影显装甲Λ“艾克莱尔”
local s,id,o=GetID()
local LINGYI_CODE=6100542 --衡影显者-令仪
function s.initial_effect(c)
	--超量召唤：7星怪兽或者念动力族「影显」怪兽×2（必须包含炎属性；受「衡影显者-令仪」适用且本回合同名卡被除外过时可用1只）
	aux.AddXyzProcedureLevelFree(c,s.mfilter,s.xyzcheck,2,2,s.ovfilter,aux.Stringid(id,0),s.xyzop)
	c:EnableReviveLimit()
	--①：双方回合，最多有超量素材数量的对方场上·墓地的卡里侧除外
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,1))
	e1:SetCategory(CATEGORY_REMOVE)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetRange(LOCATION_MZONE)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e1:SetCountLimit(1)
	e1:SetTarget(s.rmtg)
	e1:SetOperation(s.rmop)
	c:RegisterEffect(e1)
	--②：除外中，每次怪兽的效果发动时可让1张除外卡回卡组底；本回合已回2张以上则可回额外并超量召唤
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
	--全局监听：记录本回合是否有「影显装甲Λ“艾克莱尔”」被表侧除外过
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
		and (c:IsXyzLevel(xyzc,7) or (c:IsRace(RACE_PSYCHO) and c:IsSetCard(0x5615)))
end
function s.xyzcheck(g)
	return g:IsExists(Card.IsAttribute,1,nil,ATTRIBUTE_FIRE)
end
function s.ovfilter(c,e,tp,xyzc)
	local p=tp or c:GetControler()
	local xc=xyzc or (e and e:GetHandler())
	return Duel.IsPlayerAffectedByEffect(p,LINGYI_CODE) and Duel.GetFlagEffect(0,id+100000000)>0
		and c:IsFaceup() and c:IsXyzType(TYPE_MONSTER) and c:IsAttribute(ATTRIBUTE_FIRE)
		and ((xc and c:IsXyzLevel(xc,7) or c:IsLevel(7)) or (c:IsRace(RACE_PSYCHO) and c:IsSetCard(0x5615)))
end
function s.xyzop(e,tp,chk)
	if chk==0 then return Duel.IsPlayerAffectedByEffect(tp,LINGYI_CODE)
		and Duel.GetFlagEffect(0,id+100000000)>0 end
	return true
end
function s.rmfilter(c,tp)
	return c:IsAbleToRemove(tp,POS_FACEDOWN)
end
function s.rmtg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	local ct=c:GetOverlayCount()
	if chk==0 then return ct>0 and Duel.IsExistingMatchingCard(s.rmfilter,tp,0,LOCATION_ONFIELD+LOCATION_GRAVE,1,nil,tp) end
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,1-tp,LOCATION_ONFIELD+LOCATION_GRAVE)
end
function s.rmop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	local ct=c:GetOverlayCount()
	if ct<=0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.rmfilter),tp,0,LOCATION_ONFIELD+LOCATION_GRAVE,1,ct,nil,tp)
	if #g>0 then
		Duel.HintSelection(g)
		Duel.Remove(g,POS_FACEDOWN,REASON_EFFECT)
	end
end
function s.mfilter2(c,xyzc)
	return c:IsCanBeXyzMaterial(xyzc) and s.mfilter(c,xyzc)
end
function s.xyzfilter(c)
	return c:IsCode(id) and c:IsXyzSummonable(nil)
end
function s.rmcon2(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsFaceup() and c:GetFlagEffect(FLAG_ID_CHAINING)>0 and re:IsActiveType(TYPE_MONSTER)
		and (Duel.IsExistingMatchingCard(Card.IsAbleToDeck,tp,LOCATION_REMOVED,0,1,c)
		or (Duel.GetFlagEffect(tp,id+200000000)>=2 and c:IsAbleToExtra()))
end
function s.rmop2(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsFaceup() or not c:IsLocation(LOCATION_REMOVED) then return end
	local hinted=false
	if Duel.IsExistingMatchingCard(Card.IsAbleToDeck,tp,LOCATION_REMOVED,0,1,c)
		and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then
		Duel.Hint(HINT_CARD,0,id)
		hinted=true
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
		local g=Duel.SelectMatchingCard(tp,Card.IsAbleToDeck,tp,LOCATION_REMOVED,0,1,1,c)
		if #g>0 and Duel.SendtoDeck(g,nil,SEQ_DECKBOTTOM,REASON_EFFECT)>0
			and g:GetFirst():IsLocation(LOCATION_DECK+LOCATION_EXTRA) then
			Duel.RegisterFlagEffect(tp,id+200000000,RESET_PHASE+PHASE_END,0,1)
		end
	end
	if c:IsLocation(LOCATION_REMOVED) and c:IsFaceup() and Duel.GetFlagEffect(tp,id+200000000)>=2
		and c:IsAbleToExtra() then
		if not hinted then Duel.Hint(HINT_CARD,0,id) end
		if Duel.SendtoDeck(c,nil,SEQ_DECKTOP,REASON_EFFECT)>0 and c:IsLocation(LOCATION_EXTRA)
			and Duel.IsExistingMatchingCard(s.xyzfilter,tp,LOCATION_EXTRA,0,1,nil)
			and Duel.SelectYesNo(tp,aux.Stringid(id,3)) then
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
			local xyz=Duel.SelectMatchingCard(tp,s.xyzfilter,tp,LOCATION_EXTRA,0,1,1,nil):GetFirst()
			if xyz then
				Duel.XyzSummon(tp,xyz,nil)
			end
		end
	end
end