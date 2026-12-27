--影显装甲Κ“卡德尔”
local s,id,o=GetID()
local LINGYI_CODE=6100542 --衡影显者-令仪
function s.initial_effect(c)
	--超量召唤：9星怪兽或者念动力族「影显」怪兽×3（必须包含光属性；受「衡影显者-令仪」适用且本回合同名卡被除外过时可用2只）
	aux.AddXyzProcedureLevelFree(c,s.mfilter,s.xyzcheck,2,3)
	c:EnableReviveLimit()
	--①：双方战斗阶段·主要阶段2，最多有超量素材数量的对方攻击表示怪兽破坏并烧血
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_DESTROY+CATEGORY_DAMAGE)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetRange(LOCATION_MZONE)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_BATTLE_START+TIMING_BATTLE_END+TIMING_MAIN_END)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.descon)
	e1:SetTarget(s.destg)
	e1:SetOperation(s.desop)
	c:RegisterEffect(e1)
	--②：除外中，每次怪兽攻击宣言时可让1张除外卡回卡组底；本回合已回3张以上则可回额外并超量召唤
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EVENT_ATTACK_ANNOUNCE)
	e2:SetRange(LOCATION_REMOVED)
	e2:SetCondition(s.rmcon)
	e2:SetOperation(s.rmop)
	c:RegisterEffect(e2)
	--全局监听：记录本回合是否有「影显装甲Κ“卡德尔”」被表侧除外过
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
		and (c:IsXyzLevel(xyzc,9) or (c:IsRace(RACE_PSYCHO) and c:IsSetCard(0x5615)))
end
function s.xyzcheck(g)
	if not g:IsExists(Card.IsAttribute,1,nil,ATTRIBUTE_LIGHT) then return false end
	if #g==3 then return true end
	if #g==2 then
		local tp=g:GetFirst():GetControler()
		return Duel.IsPlayerAffectedByEffect(tp,LINGYI_CODE) and Duel.GetFlagEffect(0,id+100000000)>0
	end
	return false
end
function s.descon(e,tp,eg,ep,ev,re,r,rp)
	return Duel.IsBattlePhase() or Duel.GetCurrentPhase()==PHASE_MAIN2
end
function s.desfilter(c)
	return c:IsFaceup()
end
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	local ct=c:GetOverlayCount()
	if chk==0 then return ct>0 and Duel.IsExistingMatchingCard(s.desfilter,tp,0,LOCATION_MZONE,1,nil) end
	local g=Duel.GetMatchingGroup(s.desfilter,tp,0,LOCATION_MZONE,nil)
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
	Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,0)
end
function s.desop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	local ct=c:GetOverlayCount()
	if ct<=0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
	local g=Duel.SelectMatchingCard(tp,s.desfilter,tp,0,LOCATION_MZONE,1,ct,nil)
	if #g>0 then
		Duel.HintSelection(g)
		if Duel.Destroy(g,REASON_EFFECT)>0 then
			local og=Duel.GetOperatedGroup()
			local dam=og:GetSum(Card.GetPreviousAttackOnField)
			if dam>0 then
				Duel.Damage(1-tp,dam,REASON_EFFECT)
			end
		end
	end
end
function s.xyzfilter(c)
	return c:IsCode(id) and c:IsXyzSummonable(nil)
end
function s.rmcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsFaceup() and (Duel.IsExistingMatchingCard(Card.IsAbleToDeck,tp,LOCATION_REMOVED,0,1,c)
		or (Duel.GetFlagEffect(tp,id+200000000)>=3 and c:IsAbleToExtra()))
end
function s.rmop(e,tp,eg,ep,ev,re,r,rp)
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