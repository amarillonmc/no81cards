-- 恶道循行
local cm,m,o=GetID()

-- 战斗语音：台词登记在本体 60013085 的 str8~str15
function cm.battlevoice()
	Duel.Hint(24,0,aux.Stringid(60013085,math.random(7,14)))
end
function cm.initial_effect(c)
	-- 卡名记述：「露西亚·逆冕」
	aux.AddCodeList(c,60013085)

	-- ①
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(m,0))
	e1:SetCategory(CATEGORY_DESTROY+CATEGORY_DRAW+CATEGORY_REMOVE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(cm.tg1)
	e1:SetOperation(cm.op1)
	c:RegisterEffect(e1)

	-- ②：墓地除外才能发动（1速，自己主阶段）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(m,2))
	e2:SetCategory(CATEGORY_DESTROY+CATEGORY_TOGRAVE)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(cm.tg2)
	e2:SetOperation(cm.op2)
	c:RegisterEffect(e2)
end

-- 自己场上（含场地、灵摆区）
function cm.sfield(tp)
	return LOCATION_ONFIELD+LOCATION_FZONE+LOCATION_PZONE
end
function cm.emptyfield(tp,ex)
	return not Duel.IsExistingMatchingCard(aux.TRUE,tp,LOCATION_ONFIELD+LOCATION_FZONE+LOCATION_PZONE,0,1,ex)
end
function cm.tg1(e,tp,eg,ep,ev,re,r,rp,chk)
	local loc=cm.sfield(tp)
	if chk==0 then
		return Duel.IsExistingMatchingCard(aux.TRUE,tp,loc,0,1,e:GetHandler())
			and Duel.IsPlayerCanDraw(tp,1)
	end
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,nil,2,tp,loc)
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,2)
end
function cm.op1(e,tp,eg,ep,ev,re,r,rp)
	local loc=cm.sfield(tp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
	local g=Duel.SelectMatchingCard(tp,aux.TRUE,tp,loc,0,0,2,e:GetHandler())
	if g:GetCount()==0 then return end
	local ct=Duel.Destroy(g,REASON_EFFECT)
	if ct>0 then Duel.Draw(tp,ct,REASON_EFFECT) end
	if cm.emptyfield(tp,e:GetHandler()) and ct>0 then
		local rg=Duel.GetMatchingGroup(Card.IsAbleToRemove,1-tp,LOCATION_EXTRA,0,nil,1-tp,POS_FACEDOWN,REASON_EFFECT)
		if rg:GetCount()>0 then
			Duel.Hint(HINT_SELECTMSG,1-tp,HINTMSG_REMOVE)
			local sg=rg:Select(1-tp,math.min(ct,rg:GetCount()),math.min(ct,rg:GetCount()),nil)
			Duel.Remove(sg,POS_FACEDOWN,REASON_EFFECT,1-tp)
		end
	end
	cm.battlevoice()
end

function cm.chlimGY(te,rp,tp)
	local tc=te:GetHandler()
	return not (tc and tc:IsLocation(LOCATION_GRAVE))
end
function cm.tg2(e,tp,eg,ep,ev,re,r,rp,chk)
	local loc=cm.sfield(tp)
	if chk==0 then return Duel.IsExistingMatchingCard(aux.TRUE,tp,loc,0,1,e:GetHandler()) end
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,nil,1,tp,loc)
	Duel.SetChainLimit(cm.chlimGY)
end
function cm.luxiafil(c)
	return c:IsCode(60013085) and c:IsAbleToGrave()
end
function cm.op2(e,tp,eg,ep,ev,re,r,rp)
	local loc=cm.sfield(tp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
	local dg=Duel.SelectMatchingCard(tp,aux.TRUE,tp,loc,0,1,1,e:GetHandler())
	if dg:GetCount()==0 then return end
	Duel.Destroy(dg,REASON_EFFECT)
	if Duel.IsExistingMatchingCard(cm.luxiafil,tp,LOCATION_DECK,0,1,nil)
		and Duel.SelectEffectYesNo(tp,e:GetHandler()) then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
		local sg=Duel.SelectMatchingCard(tp,cm.luxiafil,tp,LOCATION_DECK,0,1,1,nil)
		if sg:GetCount()>0 then Duel.SendtoGrave(sg,REASON_EFFECT) end
	end
	cm.battlevoice()
end
