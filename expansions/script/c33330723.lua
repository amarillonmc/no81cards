--残霞幻景
--c33330723（场地魔法）
local s,id,o=GetID()
function s.initial_effect(c)
--Activate
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_ACTIVATE)
	e0:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e0)
	--①：自己的主要阶段才能发动。从卡组把1张「残霞」卡除外。
	--    那之后，可以让那个卡名以外的自己被除外的1张「残霞」卡回到墓地
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_REMOVE+CATEGORY_TOGRAVE)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_FZONE)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.tg1)
	e1:SetOperation(s.op1)
	c:RegisterEffect(e1)
	--②：自己场上的「残霞」怪兽的攻击力·守备力上升自己被除外的怪兽数量×100
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_UPDATE_ATTACK)
	e2:SetRange(LOCATION_FZONE)
	e2:SetTargetRange(LOCATION_MZONE,0)
	e2:SetTarget(s.atktg)
	e2:SetValue(s.atkval)
	c:RegisterEffect(e2)
	local e3=e2:Clone()
	e3:SetCode(EFFECT_UPDATE_DEFENSE)
	c:RegisterEffect(e3)
	--③：「残霞」卡被除外的场合才能发动。墓地的这张卡回到手卡
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,4))
	e4:SetCategory(CATEGORY_TOHAND)
	e4:SetType(EFFECT_TYPE_TRIGGER_O)
	e4:SetProperty(EFFECT_FLAG_DELAY)
	e4:SetRange(LOCATION_GRAVE)
	e4:SetCode(EVENT_REMOVE)
	e4:SetCountLimit(1,id+10000)
	e4:SetCondition(s.con3)
	e4:SetTarget(s.tg3)
	e4:SetOperation(s.op3)
	c:RegisterEffect(e4)
end
--①：卡组「残霞」卡（怪兽·魔法·陷阱均可）
function s.rmfilter(c)
	return c:IsSetCard(0x555) and c:IsAbleToRemove()
end
--①：自己表侧除外的「残霞」卡，且与刚刚除外的卡卡名相异
function s.gvfilter(c,code)
	return c:IsFaceup() and c:IsSetCard(0x555) and c:IsLocation(LOCATION_REMOVED)
		and not c:IsCode(code) and c:IsAbleToGrave()
end
function s.tg1(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.rmfilter,tp,LOCATION_DECK,0,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,tp,LOCATION_DECK)
end
function s.op1(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,aux.Stringid(id,1))
	local tc=Duel.SelectMatchingCard(tp,s.rmfilter,tp,LOCATION_DECK,0,1,1,nil):GetFirst()
	if not tc then return end
	local code=tc:GetCode()
	if Duel.Remove(tc,POS_FACEUP,REASON_EFFECT)<=0 then return end
	local f=function(c) return s.gvfilter(c,code) end
	if not Duel.IsExistingMatchingCard(f,tp,LOCATION_REMOVED,0,1,nil) then return end
	if not Duel.SelectYesNo(tp,aux.Stringid(id,2)) then return end
	Duel.BreakEffect()
	Duel.Hint(HINT_SELECTMSG,tp,aux.Stringid(id,3))
	local g=Duel.SelectMatchingCard(tp,f,tp,LOCATION_REMOVED,0,1,1,nil)
	if g:GetCount()>0 then
		Duel.SendtoGrave(g,REASON_EFFECT)
	end
end
--②：自己场上的「残霞」怪兽
function s.atktg(e,c)
	return c:IsSetCard(0x555) and c:IsType(TYPE_MONSTER)
end
--②：自己表侧表示除外的怪兽数量×100
function s.atkval(e,c)
	local g=Duel.GetMatchingGroup(Card.IsFaceup,e:GetHandlerPlayer(),LOCATION_REMOVED,0,nil)
	local n=0
	local tc=g:GetFirst()
	while tc do
		if tc:IsType(TYPE_MONSTER) then n=n+1 end
		tc=g:GetNext()
	end
	return n*100
end
--③
function s.con3(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(Card.IsSetCard,1,nil,0x555)
end
function s.tg3(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsAbleToHand() end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,c,1,0,LOCATION_GRAVE)
end
function s.op3(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) and Duel.SendtoHand(c,nil,REASON_EFFECT)>0 then
		--回到手卡后给对方确认
		Duel.ConfirmCards(1-tp,c)
	end
end
