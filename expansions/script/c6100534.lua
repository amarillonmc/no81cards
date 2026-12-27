--曜影显者-灼华
local s,id,o=GetID()
function s.initial_effect(c)
	--①：双方回合1次，二选一发动（各1回合1次）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_REMOVE+CATEGORY_TODECK)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetRange(LOCATION_MZONE)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e1:SetCountLimit(1)
	e1:SetTarget(s.efftg)
	e1:SetOperation(s.effop)
	c:RegisterEffect(e1)
	--②：解放自身，额外送墓或除外，从卡组检索非炎属性「影显」怪兽
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,3))
	e2:SetCategory(CATEGORY_TOGRAVE+CATEGORY_REMOVE+CATEGORY_TOHAND+CATEGORY_SEARCH)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_HAND+LOCATION_MZONE)
	e2:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e2:SetCountLimit(1,id)
	e2:SetCost(s.thcost)
	e2:SetTarget(s.thtg)
	e2:SetOperation(s.thop)
	c:RegisterEffect(e2)
end
function s.exfilter(c)
	return c:IsSetCard(0x5615) and c:IsAbleToDeck()
end
function s.efftg(e,tp,eg,ep,ev,re,r,rp,chk)
	local g=Duel.GetDecktopGroup(tp,3)
	local b1=#g==3 and g:FilterCount(Card.IsAbleToRemove,nil,tp,POS_FACEDOWN)==3
		and (not e:IsCostChecked() or Duel.GetFlagEffect(tp,id+100000000)==0)
	local b2=#g==3 and g:IsExists(Card.IsAbleToRemove,1,nil,tp)
		and Duel.IsExistingMatchingCard(s.exfilter,tp,LOCATION_REMOVED,0,1,nil)
		and (not e:IsCostChecked() or Duel.GetFlagEffect(tp,id+200000000)==0)
	if chk==0 then return b1 or b2 end
	local op=aux.SelectFromOptions(tp,
		{b1,aux.Stringid(id,1),1},
		{b2,aux.Stringid(id,2),2})
	e:SetLabel(op)
	if op==1 then
		if e:IsCostChecked() then
			e:SetCategory(CATEGORY_REMOVE)
			Duel.RegisterFlagEffect(tp,id+100000000,RESET_PHASE+PHASE_END,0,1)
		end
		Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,3,tp,LOCATION_DECK)
	else
		if e:IsCostChecked() then
			e:SetCategory(CATEGORY_REMOVE+CATEGORY_TODECK)
			Duel.RegisterFlagEffect(tp,id+200000000,RESET_PHASE+PHASE_END,0,1)
		end
		Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,tp,LOCATION_DECK)
		Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,1,tp,LOCATION_REMOVED)
	end
end
function s.effop(e,tp,eg,ep,ev,re,r,rp)
	local op=e:GetLabel()
	if op==1 then
		local g=Duel.GetDecktopGroup(tp,3)
		if #g==3 and g:FilterCount(Card.IsAbleToRemove,nil,tp,POS_FACEDOWN)==3 then
			Duel.DisableShuffleCheck()
			Duel.Remove(g,POS_FACEDOWN,REASON_EFFECT)
		end
	elseif op==2 then
		local g=Duel.GetDecktopGroup(tp,3)
		if #g<3 then return end
		Duel.ConfirmCards(tp,g)
		local sg=g:Filter(Card.IsAbleToRemove,nil,tp)
		if #sg==0 or not Duel.IsExistingMatchingCard(s.exfilter,tp,LOCATION_REMOVED,0,1,nil) then return end
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
		local tc1=sg:Select(tp,1,1,nil):GetFirst()
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
		local tc2=Duel.SelectMatchingCard(tp,s.exfilter,tp,LOCATION_REMOVED,0,1,1,nil):GetFirst()
		if tc1 and tc2 then
			local seq=tc1:GetSequence()
			local pos=tc2:GetPosition()
			local above=g:Filter(function(c) return c:GetSequence()>seq end,nil)
			if tc2:IsFacedown() then
				Duel.ConfirmCards(1-tp,tc2)
			end
			Duel.DisableShuffleCheck()
			--注：未写明“里侧”时按规则表侧除外；若希望继承tc2的表/里侧状态，可将POS_FACEUP改为pos（提前记录tc2:GetPosition()）
			if Duel.Remove(tc1,pos,REASON_EFFECT)>0 and tc1:IsLocation(LOCATION_REMOVED) then
				Duel.SendtoDeck(tc2,nil,SEQ_DECKTOP,REASON_EFFECT)
				if tc2:IsLocation(LOCATION_DECK) and #above>0 then
					local tg={}
					for c in aux.Next(above) do
						table.insert(tg,c)
					end
					table.sort(tg,function(a,b) return a:GetSequence()<b:GetSequence() end)
					for _,c in ipairs(tg) do
						Duel.MoveSequence(c,SEQ_DECKTOP)
					end
				end
			end
		end
	end
end
function s.thcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsReleasable() end
	Duel.Release(c,REASON_COST)
end
function s.exmfilter(c)
	return c:IsSetCard(0x5615) and c:IsType(TYPE_MONSTER) and (c:IsAbleToGrave() or c:IsAbleToRemove())
end
function s.thfilter(c)
	return c:IsSetCard(0x5615) and c:IsType(TYPE_MONSTER) and not c:IsAttribute(ATTRIBUTE_FIRE) and c:IsAbleToHand()
end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.exmfilter,tp,LOCATION_EXTRA,0,1,nil)
		and Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK+LOCATION_GRAVE,0,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,0,tp,LOCATION_EXTRA)
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,0,tp,LOCATION_EXTRA)
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK+LOCATION_GRAVE)
end
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_OPERATECARD)
	local tc=Duel.SelectMatchingCard(tp,s.exmfilter,tp,LOCATION_EXTRA,0,1,1,nil):GetFirst()
	if not tc then return end
	local op=aux.SelectFromOptions(tp,
		{tc:IsAbleToGrave(),1191,1},
		{tc:IsAbleToRemove(),1192,2})
	local res=0
	if op==1 then
		res=Duel.SendtoGrave(tc,REASON_EFFECT)
	elseif op==2 then
		res=Duel.Remove(tc,POS_FACEUP,REASON_EFFECT)
	end
	if res>0 and tc:IsLocation(LOCATION_GRAVE+LOCATION_REMOVED) then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
		local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK+LOCATION_GRAVE,0,1,1,nil)
		if #g>0 then
			Duel.SendtoHand(g,nil,REASON_EFFECT)
			Duel.ConfirmCards(1-tp,g)
		end
	end
end