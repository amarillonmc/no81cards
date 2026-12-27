--人灭三恶·兰佩吉
local cm,m,o=GetID()
function cm.initial_effect(c)
	c:EnableCounterPermit(0x624,LOCATION_ONFIELD+LOCATION_DECK+LOCATION_HAND+LOCATION_GRAVE+LOCATION_REMOVED)
	--融合素材：涅格尔赫亚怪兽+永续魔法·永续陷阱2张
	aux.AddFusionProcFunFun(c,cm.ff1,cm.ff2,2,true)
	--规则上当作融合怪兽
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetProperty(EFFECT_FLAG_SINGLE_RANGE+EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE+EFFECT_FLAG_SET_AVAILABLE)
	e0:SetCode(EFFECT_ADD_TYPE)
	e0:SetRange(0xff)
	e0:SetValue(TYPE_FUSION)
	c:RegisterEffect(e0)
	--① 手卡：公开状态分支
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(m,0))
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH+CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,EFFECT_COUNT_CODE_CHAIN)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e1:SetTarget(cm.tg)
	e1:SetOperation(cm.op)
	c:RegisterEffect(e1)
	--② 融合召唤成功
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(m,1))
	e2:SetCategory(CATEGORY_REMOVE)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCountLimit(1,m)
	e2:SetCondition(cm.rmcon)
	e2:SetTarget(cm.rmtg)
	e2:SetOperation(cm.rmop)
	c:RegisterEffect(e2)
	--③ 攻守上升
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE)
	e3:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCode(EFFECT_UPDATE_ATTACK)
	e3:SetCondition(cm.upcon)
	e3:SetValue(800)
	c:RegisterEffect(e3)
	local e3d=e3:Clone()
	e3d:SetCode(EFFECT_UPDATE_DEFENSE)
	c:RegisterEffect(e3d)
end
function cm.ff1(c)
	return c:IsSetCard(0x3625) and c:IsType(TYPE_MONSTER)
end
function cm.ff2(c)
	return c:IsType(TYPE_CONTINUOUS) and c:IsType(TYPE_SPELL+TYPE_TRAP)
end
function cm.thfilter(c)
	return c:IsCode(60012387) and c:IsAbleToHand()
end
function cm.fmat(c,ec)
	return c~=ec and c:IsCanBeFusionMaterial() and c:IsAbleToGrave()
end
function cm.tg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if c:IsPublic() then
		if chk==0 then
			local chkf=tp
			local mg=Duel.GetMatchingGroup(cm.fmat,tp,LOCATION_HAND+LOCATION_MZONE,0,nil,c)
			local mf=nil
			local ce=Duel.GetChainMaterial(tp)
			if ce then
				local fgroup=ce:GetTarget()
				local mg3=fgroup(ce,e,tp)
				mf=ce:GetValue()
			end
			return c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION,tp,false,false) and c:CheckFusionMaterial(mg,mf,chkf)
		end
		e:SetLabel(1)
		Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
	else
		if chk==0 then
			local hg=Duel.GetFieldGroup(tp,LOCATION_HAND,0)
			return #hg>=2 and Duel.IsExistingMatchingCard(cm.thfilter,tp,LOCATION_DECK+LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil)
		end
		e:SetLabel(0)
		Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK+LOCATION_GRAVE+LOCATION_REMOVED)
	end
end
function cm.publiccard(tp,tc)
	Duel.ConfirmCards(1-tp,tc)
	local pe=Effect.CreateEffect(tc)
	pe:SetType(EFFECT_TYPE_SINGLE)
	pe:SetCode(EFFECT_PUBLIC)
	pe:SetProperty(EFFECT_FLAG_CLIENT_HINT)
	pe:SetDescription(aux.Stringid(m,2))
	pe:SetReset(RESET_PHASE+PHASE_END)
	tc:RegisterEffect(pe)
end
function cm.op(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	if e:GetLabel()==1 then
		local chkf=tp
		local mg=Duel.GetMatchingGroup(cm.fmat,tp,LOCATION_HAND+LOCATION_MZONE,0,nil,c)
		local ce=Duel.GetChainMaterial(tp)
		local mf,fgroup,mg3=nil
		if ce then
			mf=ce:GetValue()
			fgroup=ce:GetTarget()
			mg3=fgroup(ce,e,tp)
		end
		if c:CheckFusionMaterial(mg,mf,chkf) then
			if ce and Duel.SelectYesNo(tp,ce:GetDescription()) then
				local mat2=Duel.SelectFusionMaterial(tp,c,mg3,nil,chkf)
				local fop=ce:GetOperation()
				fop(ce,e,tp,c,mat2)
			else
				local mat=Duel.SelectFusionMaterial(tp,c,mg,nil,chkf)
				c:SetMaterial(mat)
				Duel.SendtoGrave(mat,REASON_EFFECT+REASON_MATERIAL+REASON_FUSION)
				Duel.BreakEffect()
				Duel.SpecialSummon(c,SUMMON_TYPE_FUSION,tp,tp,false,false,POS_FACEUP)
			end
			c:CompleteProcedure()
		end
	else
		local hg=Duel.GetFieldGroup(tp,LOCATION_HAND,0)
		hg:RemoveCard(c)
		if #hg==0 then return end
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONFIRM)
		local oc=hg:Select(tp,1,1,nil):GetFirst()
		cm.publiccard(tp,c)
		if oc then cm.publiccard(tp,oc) end
		Duel.ShuffleHand(tp)
		if Duel.IsExistingMatchingCard(cm.thfilter,tp,LOCATION_DECK+LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil) then
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
			local g=Duel.SelectMatchingCard(tp,cm.thfilter,tp,LOCATION_DECK+LOCATION_GRAVE+LOCATION_REMOVED,0,1,1,nil)
			if #g>0 then
				Duel.SendtoHand(g,nil,REASON_EFFECT)
				Duel.ConfirmCards(1-tp,g)
			end
		end
	end
end
function cm.rmcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():GetSummonType()==SUMMON_TYPE_FUSION
end
function cm.rmtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	Duel.SetOperationInfo(0,CATEGORY_ANNOUNCE,nil,0,tp,ANNOUNCE_CARD)
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,0,1-tp,0)
end
function cm.rmop(e,tp,eg,ep,ev,re,r,rp)
	local ac=Duel.AnnounceCard(tp)
	local loc=LOCATION_HAND+LOCATION_DECK+LOCATION_EXTRA+LOCATION_MZONE+LOCATION_SZONE+LOCATION_GRAVE+LOCATION_REMOVED
	local all=Duel.GetFieldGroup(tp,0,loc)
	if #all>0 then Duel.ConfirmCards(tp,all) end
	local g=Duel.GetMatchingGroup(Card.IsCode,tp,0,loc,nil,ac)
	if #g>0 then Duel.Remove(g,POS_FACEDOWN,REASON_EFFECT) end
	Duel.ShuffleDeck(1-tp)
	Duel.SetLP(1-tp,math.ceil(Duel.GetLP(1-tp)/2))
end
function cm.upcon(e)
	return e:GetHandler():GetCounter(0x624)>0
end
