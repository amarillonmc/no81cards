--残霞幻彩 夜辉云
--c33330713
local s,id,o=GetID()
--33330700：本卡②赋予的「墓地发动的效果变成对方回合也能发动」标记（不给时限，只要还在墓地就有效）
s.GRANT=33330700
--「盖放」用的 CATEGORY 常量兜底（不同 lib 版本命名不同，取得到哪个用哪个）
local cat_set=CATEGORY_SSET
function s.initial_effect(c)
	--超量：包含「残霞」怪兽的4星怪兽×2
	aux.AddXyzProcedure(c,nil,4,2,nil,s.lcheck,2)
	c:EnableReviveLimit()
	--①：这张卡特殊召唤成功的场合，把超量素材全部除外才能发动，
	--    从手卡·卡组把1张「残霞」速攻魔法卡或陷阱卡在自己场上盖放，这个效果盖放的卡在盖放的回合也能发动
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	if cat_set then e1:SetCategory(cat_set) end
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCountLimit(1,id)
	e1:SetCost(s.rmcost0)
	e1:SetTarget(s.settg)
	e1:SetOperation(s.setop)
	c:RegisterEffect(e1)
	--②：自己·对方的主要阶段，把场上的这张卡直到回合结束时除外才能发动，
	--    这个卡名以外自己被除外的1只「残霞」怪兽回到墓地，那只怪兽在墓地发动的效果变成对方回合也能发动的效果
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_TOGRAVE)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_MZONE)
	e2:SetHintTiming(0,TIMING_MAIN_END)
	e2:SetCountLimit(1,id+10000)
	e2:SetCondition(s.rmcon)
	e2:SetCost(s.rmcost)
	e2:SetTarget(s.rmtg)
	e2:SetOperation(s.rmop)
	c:RegisterEffect(e2)
end
--超量素材条件：素材组里至少有1只「残霞」怪兽
function s.lcheck(g,lc)
	return g:IsExists(Card.IsSetCard,1,nil,0x555)
end
--①cost：把超量素材全部除外
function s.rmcost0(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:GetOverlayCount()>0 end
	local og=c:GetOverlayGroup()
	if og:GetCount()>0 then
		Duel.Remove(og,POS_FACEUP,REASON_COST)
	end
end
--「残霞」速攻魔法卡或陷阱卡
function s.setfilter(c)
	return c:IsSetCard(0x555) and c:IsSSetable()
		and (c:IsType(TYPE_QUICKPLAY) or c:IsType(TYPE_TRAP))
end
function s.settg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
			and Duel.IsExistingMatchingCard(s.setfilter,tp,LOCATION_HAND+LOCATION_DECK,0,1,nil)
	end
	if cat_set then Duel.SetOperationInfo(0,cat_set,nil,1,tp,LOCATION_HAND+LOCATION_DECK) end
end
function s.setop(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)
	local tc=Duel.SelectMatchingCard(tp,s.setfilter,tp,LOCATION_HAND+LOCATION_DECK,0,1,1,nil):GetFirst()
	if not tc then return end
	if Duel.SSet(tp,tc)>0 then
	Duel.ConfirmCards(1-tp,tc)
		--这个效果盖放的卡在盖放的回合也能发动
		local code=nil
		if tc:IsType(TYPE_TRAP) then
			code=EFFECT_TRAP_ACT_IN_SET_TURN
		else
			code=EFFECT_QP_ACT_IN_SET_TURN
		end
		if code then
			local e1=Effect.CreateEffect(e:GetHandler())
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(code)
			if EFFECT_FLAG_SET_AVAILABLE then e1:SetProperty(EFFECT_FLAG_SET_AVAILABLE) end
			e1:SetReset(RESET_EVENT+RESETS_STANDARD)
			tc:RegisterEffect(e1)
		end
	end
end
function s.rmcon(e,tp,eg,ep,ev,re,r,rp)
	return Duel.GetCurrentPhase()==PHASE_MAIN1 or Duel.GetCurrentPhase()==PHASE_MAIN2
end
--②cost：把场上的这张卡直到回合结束时除外（临时除外，回合结束阶段回到场上）
function s.rmcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsAbleToRemoveAsCost() end
	if Duel.Remove(c,POS_FACEUP,REASON_COST+REASON_TEMPORARY)~=0 then
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		e1:SetCode(EVENT_PHASE+PHASE_END)
		e1:SetCountLimit(1)
		e1:SetLabel(Duel.GetTurnCount())
		e1:SetLabelObject(c)
		e1:SetCondition(s.retcon)
		e1:SetOperation(s.retop)
		e1:SetReset(RESET_PHASE+PHASE_END)
		Duel.RegisterEffect(e1,tp)
	end
end
function s.retcon(e,tp,eg,ep,ev,re,r,rp)
	local tc=e:GetLabelObject()
	return tc:IsLocation(LOCATION_REMOVED) and tc:IsFaceup() and Duel.GetTurnCount()==e:GetLabel()
end
function s.retop(e,tp,eg,ep,ev,re,r,rp)
	local tc=e:GetLabelObject()
	Duel.ReturnToField(tc)
end
function s.rmfilter(c)
	if c:IsLocation(LOCATION_DECK) then
		return not c:IsCode(id) and c:IsSetCard(0x555)
			and c:IsType(TYPE_MONSTER) and c:IsAbleToGrave()
	end
	return not c:IsCode(id) and c:IsFaceup() and c:IsSetCard(0x555)
		and c:IsType(TYPE_MONSTER) and c:IsAbleToGrave()
end
function s.rmtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.IsExistingMatchingCard(s.rmfilter,tp,LOCATION_DECK+LOCATION_REMOVED,0,1,nil)
	end
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_DECK+LOCATION_REMOVED)
end
function s.rmop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
	local tc=Duel.SelectMatchingCard(tp,s.rmfilter,tp,LOCATION_DECK+LOCATION_REMOVED,0,1,1,nil):GetFirst()
	if tc and Duel.SendtoGrave(tc,REASON_EFFECT)>0 and tc:IsLocation(LOCATION_GRAVE) then
		--那只怪兽在墓地发动的效果在对方回合也能发动（只要还留在墓地就一直有效）
		--带 EFFECT_FLAG_CLIENT_HINT + strings[4]，客户端会在那只怪兽上显示提示文本
		tc:RegisterFlagEffect(s.GRANT,RESET_EVENT+RESETS_STANDARD,EFFECT_FLAG_CLIENT_HINT,1,0,aux.Stringid(id,4))
	end
end
