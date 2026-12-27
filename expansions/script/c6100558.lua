--影显装甲Θ“福瓦耶”
local s,id,o=GetID()
local LINGYI_CODE=6100542 --衡影显者-令仪
function s.initial_effect(c)
	--超量召唤：5星怪兽或者念动力族「影显」怪兽×2（必须包含暗属性；受「衡影显者-令仪」适用且本回合同名卡被除外过时可用1只）
	aux.AddXyzProcedureLevelFree(c,s.mfilter,s.xyzcheck,2,2,s.ovfilter,aux.Stringid(id,0),s.xyzop)
	c:EnableReviveLimit()
	--①：双方回合，场上1张卡效果无效，结束阶段从卡组盖放1张「影显」陷阱卡
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,1))
	e1:SetCategory(CATEGORY_DISABLE+CATEGORY_SSET)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetRange(LOCATION_MZONE)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.negtg)
	e1:SetOperation(s.negop)
	c:RegisterEffect(e1)
	--②：除外中，每次魔法卡的效果发动时可让1张其他除外卡回卡组底；本回合已回2张以上则自身回额外，那之后可超量召唤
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
	e2:SetCondition(s.rmcon)
	e2:SetOperation(s.rmop)
	c:RegisterEffect(e2)
	--全局监听：记录本回合是否有「影显装甲Θ“福瓦耶”」被表侧除外过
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
		and (c:IsXyzLevel(xyzc,5) or (c:IsRace(RACE_PSYCHO) and c:IsSetCard(0x5615)))
end
function s.xyzcheck(g)
	return g:IsExists(Card.IsAttribute,1,nil,ATTRIBUTE_DARK)
end
function s.ovfilter(c,e,tp,xyzc)
	local p=tp or c:GetControler()
	local xc=xyzc or (e and e:GetHandler())
	return Duel.IsPlayerAffectedByEffect(p,LINGYI_CODE) and Duel.GetFlagEffect(0,id+100000000)>0
		and c:IsFaceup() and c:IsXyzType(TYPE_MONSTER) and c:IsAttribute(ATTRIBUTE_DARK)
		and ((xc and c:IsXyzLevel(xc,5) or c:IsLevel(5)) or (c:IsRace(RACE_PSYCHO) and c:IsSetCard(0x5615)))
end
function s.xyzop(e,tp,chk)
	if chk==0 then return Duel.IsPlayerAffectedByEffect(tp,LINGYI_CODE)
		and Duel.GetFlagEffect(0,id+100000000)>0 end
	return true
end
function s.negtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(aux.NegateAnyFilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,nil,1,PLAYER_ALL,LOCATION_ONFIELD)
end
function s.negop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DISABLE)
	local g=Duel.SelectMatchingCard(tp,aux.NegateAnyFilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,1,nil)
	local tc=g:GetFirst()
	if tc then
		Duel.HintSelection(g)
		Duel.NegateRelatedChain(tc,RESET_TURN_SET)
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_DISABLE)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e1)
		local e2=e1:Clone()
		e2:SetCode(EFFECT_DISABLE_EFFECT)
		e2:SetValue(RESET_TURN_SET)
		tc:RegisterEffect(e2)
		if tc:IsType(TYPE_TRAPMONSTER) then
			local e3=e1:Clone()
			e3:SetCode(EFFECT_DISABLE_TRAPMONSTER)
			tc:RegisterEffect(e3)
		end
	end
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e4:SetCode(EVENT_PHASE+PHASE_END)
	e4:SetCountLimit(1)
	e4:SetCondition(s.setcon)
	e4:SetOperation(s.setop)
	e4:SetReset(RESET_PHASE+PHASE_END)
	Duel.RegisterEffect(e4,tp)
end
function s.setfilter(c)
	return c:IsSetCard(0x5615) and c:IsType(TYPE_TRAP) and c:IsSSetable()
end
function s.setcon(e,tp,eg,ep,ev,re,r,rp)
	return Duel.IsExistingMatchingCard(s.setfilter,tp,LOCATION_DECK,0,1,nil)
end
function s.setop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_CARD,0,id)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)
	local g=Duel.SelectMatchingCard(tp,s.setfilter,tp,LOCATION_DECK,0,1,1,nil)
	if #g>0 then
		Duel.SSet(tp,g)
	end
end
function s.xyzfilter(c)
	return c:IsCode(id) and c:IsXyzSummonable(nil)
end
function s.rmcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsFaceup() and c:GetFlagEffect(FLAG_ID_CHAINING)>0 and re:IsActiveType(TYPE_SPELL)
		and (Duel.IsExistingMatchingCard(Card.IsAbleToDeck,tp,LOCATION_REMOVED,0,1,c)
		or (Duel.GetFlagEffect(tp,id+200000000)>=2 and c:IsAbleToExtra()))
end
function s.rmop(e,tp,eg,ep,ev,re,r,rp)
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