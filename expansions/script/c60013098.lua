-- 无神誓约
local cm,m,o=GetID()

-- 战斗语音：台词登记在本体 60013085 的 str8~str15
function cm.battlevoice()
	Duel.Hint(24,0,aux.Stringid(60013085,math.random(7,14)))
end
function cm.initial_effect(c)
	-- 卡名记述：「露西亚·逆冕」
	aux.AddCodeList(c,60013085)

	-- 装备限制
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e0:SetCode(EFFECT_EQUIP_LIMIT)
	e0:SetValue(cm.eqlimit)
	c:RegisterEffect(e0)

	-- ①：自己的基本分是8000以下的场合，变为8000
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e1:SetCode(EVENT_ADJUST)
	e1:SetRange(LOCATION_SZONE)
	e1:SetCondition(cm.lpcon)
	e1:SetOperation(cm.lpop)
	c:RegisterEffect(e1)

	-- ②：自己场上的「露西亚·逆冕」可以守备表示攻击（用守备力算伤害）、不能直接攻击
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_DEFENSE_ATTACK)
	e2:SetRange(LOCATION_SZONE)
	e2:SetTargetRange(LOCATION_MZONE,0)
	e2:SetTarget(cm.luxiafil2)
	e2:SetValue(1)
	c:RegisterEffect(e2)
	local e3=e2:Clone()
	e3:SetCode(EFFECT_CANNOT_DIRECT_ATTACK)
	c:RegisterEffect(e3)

	-- ③：从场上离开的场合才能发动
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(m,2))
	e4:SetCategory(CATEGORY_TOHAND)
	e4:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e4:SetCode(EVENT_LEAVE_FIELD)
	e4:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
	e4:SetCountLimit(1,m)
	e4:SetCondition(cm.descon)
	e4:SetTarget(cm.tg3)
	e4:SetOperation(cm.op3)
	c:RegisterEffect(e4)
end

function cm.eqlimit(e,c)
	return c:IsCode(60013085)
end
function cm.luxiafil(c)
	return c:IsCode(60013085)
end
-- FIELD 持续效果 SetTarget 回调签名 (e,c)
function cm.luxiafil2(e,c)
	return c:IsCode(60013085)
end
function cm.lpcon(e,tp,eg,ep,ev,re,r,rp)
	return Duel.GetLP(tp)<=8000 and Duel.GetLP(tp)~=8000
end
function cm.lpop(e,tp,eg,ep,ev,re,r,rp)
	Duel.SetLP(tp,8000)
	cm.battlevoice()
end
function cm.descon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsPreviousLocation(LOCATION_ONFIELD)
end
function cm.tg3(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)>0 end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
function cm.op3(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)==0 then return end
	Duel.ConfirmDecktop(tp,3)
	local g=Duel.GetDecktopGroup(tp,3)
	if g:GetCount()==0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local tc=g:Select(tp,1,1,nil):GetFirst()
	if tc then
		Duel.DisableShuffleCheck()
		Duel.SendtoHand(tc,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,tc)
		g:RemoveCard(tc)
		if g:GetCount()>0 then Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT) end
	end
	cm.battlevoice()
end
