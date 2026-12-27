--影显定影
local s,id,o=GetID()
function s.initial_effect(c)
	--「影显」怪兽在自己场上存在的场合，盖放的回合也能发动
	local e0=Effect.CreateEffect(c)
	e0:SetDescription(aux.Stringid(id,2))
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetProperty(EFFECT_FLAG_SET_AVAILABLE)
	e0:SetCode(EFFECT_QP_ACT_IN_SET_TURN)
	e0:SetCondition(s.actcon)
	c:RegisterEffect(e0)
	--「影显」怪兽在自己场上存在的场合，对方回合也能从手卡发动
	local e0b=Effect.CreateEffect(c)
	e0b:SetDescription(aux.Stringid(id,3))
	e0b:SetType(EFFECT_TYPE_SINGLE)
	e0b:SetCode(EFFECT_QP_ACT_IN_NTPHAND)
	e0b:SetCondition(s.actcon)
	c:RegisterEffect(e0b)
	--①：二选一发动（各1回合只能选择1次）
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_REMOVE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
end
function s.cfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x5615)
end
function s.actcon(e)
	return Duel.IsExistingMatchingCard(s.cfilter,e:GetHandlerPlayer(),LOCATION_MZONE,0,1,nil)
end
function s.rmfilter(c,tp)
	return c:IsAbleToRemove(tp,POS_FACEDOWN)
end
function s.revfilter(c)
	return c:IsSetCard(0x5615) and c:IsType(TYPE_MONSTER)
end
function s.getattr(c)
	return c:IsFacedown() and c:GetOriginalAttribute() or c:GetAttribute()
end
function s.revcheck(g)
	return g:GetClassCount(s.getattr)==#g
end
function s.xyzfilter(c)
	return c:IsSetCard(0x5615) and c:IsXyzSummonable(nil)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	local b1=Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and Duel.IsPlayerCanSpecialSummonMonster(tp,id,0x5615,TYPE_MONSTER+TYPE_NORMAL,0,0,3,RACE_PSYCHO,ATTRIBUTE_LIGHT)
		and (not e:IsCostChecked() or Duel.GetFlagEffect(tp,id+100000000)==0)
	local b2=Duel.IsTurnPlayer(tp)
		and Duel.IsExistingMatchingCard(s.rmfilter,tp,0,LOCATION_ONFIELD,1,nil,tp)
		and Duel.IsExistingMatchingCard(s.revfilter,tp,LOCATION_HAND+LOCATION_MZONE,0,1,nil)
		and (not e:IsCostChecked() or Duel.GetFlagEffect(tp,id+200000000)==0)
	if chk==0 then return b1 or b2 end
	local op=aux.SelectFromOptions(tp,
		{b1,aux.Stringid(id,0),1},
		{b2,aux.Stringid(id,1),2})
	e:SetLabel(op)
	if op==1 then
		if e:IsCostChecked() then
			e:SetCategory(CATEGORY_SPECIAL_SUMMON)
			Duel.RegisterFlagEffect(tp,id+100000000,RESET_PHASE+PHASE_END,0,1)
		end
		Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
	else
		if e:IsCostChecked() then
			e:SetCategory(CATEGORY_REMOVE)
			Duel.RegisterFlagEffect(tp,id+200000000,RESET_PHASE+PHASE_END,0,1)
		end
		Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,1-tp,LOCATION_ONFIELD)
	end
end
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	local op=e:GetLabel()
	if op==1 then
		local c=e:GetHandler()
		if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 or not c:IsRelateToEffect(e)
			or not Duel.IsPlayerCanSpecialSummonMonster(tp,id,0x5615,TYPE_MONSTER+TYPE_NORMAL,0,0,3,RACE_PSYCHO,ATTRIBUTE_LIGHT) then return end
		c:AddMonsterAttribute(TYPE_NORMAL,ATTRIBUTE_LIGHT,RACE_PSYCHO,3,0,0)
		if Duel.SpecialSummon(c,0,tp,tp,true,false,POS_FACEUP)>0
			and Duel.IsExistingMatchingCard(s.xyzfilter,tp,LOCATION_EXTRA,0,1,nil)
			and Duel.SelectYesNo(tp,aux.Stringid(id,4)) then
			Duel.BreakEffect()
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
			local xyz=Duel.SelectMatchingCard(tp,s.xyzfilter,tp,LOCATION_EXTRA,0,1,1,nil):GetFirst()
			if xyz then
				Duel.XyzSummon(tp,xyz,nil)
			end
		end
	elseif op==2 then
		local rg=Duel.GetMatchingGroup(s.rmfilter,tp,0,LOCATION_ONFIELD,nil,tp)
		local mg=Duel.GetMatchingGroup(s.revfilter,tp,LOCATION_HAND+LOCATION_MZONE,0,nil)
		if #rg==0 or #mg==0 then return end
		local maxct=math.min(3,#rg)
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONFIRM)
		local sg=mg:SelectSubGroup(tp,s.revcheck,false,1,maxct)
		if not sg or #sg==0 then return end
		local cg=sg:Filter(function(c) return c:IsLocation(LOCATION_HAND) or c:IsFacedown() end,nil)
		local fg=sg:Filter(function(c) return c:IsLocation(LOCATION_MZONE) and c:IsFaceup() end,nil)
		if #cg>0 then
			Duel.ConfirmCards(1-tp,cg)
			if cg:IsExists(Card.IsLocation,1,nil,LOCATION_HAND) then
				Duel.ShuffleHand(tp)
			end
		end
		if #fg>0 then
			Duel.HintSelection(fg)
		end
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
		local tg=rg:Select(tp,#sg,#sg,nil)
		if #tg>0 then
			Duel.HintSelection(tg)
			Duel.Remove(tg,POS_FACEDOWN,REASON_EFFECT)
		end
	end
end