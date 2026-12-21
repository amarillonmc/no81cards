--残霞交映
--c33330722
local s,id,o=GetID()
function s.initial_effect(c)
	--①：从卡组把3只「残霞」怪兽给对方确认，对方从那之中随机选1张。
	--    那张卡加入手卡，其余的卡除外
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH+CATEGORY_REMOVE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.tg1)
	e1:SetOperation(s.op1)
	c:RegisterEffect(e1)
	--②：自己场上的「残霞」卡被效果破坏的场合，可以作为代替把墓地的这张卡除外
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,2))
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EFFECT_DESTROY_REPLACE)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,id+10000)
	e2:SetTarget(s.reptg)
	e2:SetValue(s.repval)
	c:RegisterEffect(e2)
end
--Group → Lua 数组（RandomSelect 缺失时的兜底用；只在数组上操作，不在迭代 Group 时改动它）
function s.tolist(g)
	local t={}
	local x=g:GetFirst()
	while x do
		t[#t+1]=x
		x=g:GetNext()
	end
	return t
end
--①：卡组·「残霞」怪兽
function s.tgfilter(c)
	return c:IsSetCard(0x555) and c:IsType(TYPE_MONSTER) and c:IsAbleToHand()
end
function s.tg1(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.tgfilter,tp,LOCATION_DECK,0,3,nil) end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,2,tp,LOCATION_DECK)
end
function s.op1(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,aux.Stringid(id,1))
	local g=Duel.SelectMatchingCard(tp,s.tgfilter,tp,LOCATION_DECK,0,3,3,nil)
	if g:GetCount()<3 then return end
	Duel.ConfirmCards(1-tp,g)
	--对方从那之中随机选1张
	local pick=nil
	if g.RandomSelect then
		local sg=g:RandomSelect(1-tp,1)
		if sg then pick=sg:GetFirst() end
	end
	if not pick then
		local t=s.tolist(g)
		if #t>0 then pick=t[math.random(#t)] end
	end
	if not pick then return end
	g:RemoveCard(pick)
	if Duel.SendtoHand(pick,nil,REASON_EFFECT)>0 then
		Duel.ConfirmCards(1-tp,pick)
	end
	local og=g:Filter(Card.IsAbleToRemove,nil)
	if og:GetCount()>0 then
		Duel.Remove(og,POS_FACEUP,REASON_EFFECT)
	end
	Duel.ShuffleDeck(tp)
end
--②：自己场上的「残霞」卡被效果破坏的代替
function s.repfilter(c,tp)
	return c:IsFaceup() and c:IsSetCard(0x555) and c:IsControler(tp)
		and c:IsLocation(LOCATION_ONFIELD)
		and c:IsReason(REASON_EFFECT) and not c:IsReason(REASON_REDIRECT)
end
function s.repval(e,c)
	return s.repfilter(c,e:GetHandlerPlayer())
end
function s.reptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsAbleToRemove() and eg:IsExists(s.repfilter,1,nil,tp) end
	if Duel.SelectEffectYesNo(tp,c) then
		Duel.Remove(c,POS_FACEUP,REASON_EFFECT+REASON_REPLACE)
		return true
	end
	return false
end
