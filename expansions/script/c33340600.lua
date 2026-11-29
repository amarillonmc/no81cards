--大繁盛开，幻命织华
local s,id,o=GetID()
function s.initial_effect(c)
	aux.AddCodeList(c,33344455,33340530)
	aux.EnableChangeCode(c,33340530,LOCATION_HAND+LOCATION_DECK+LOCATION_GRAVE+LOCATION_REMOVED)
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id+EFFECT_COUNT_CODE_DUEL+EFFECT_COUNT_CODE_OATH)
	e1:SetCondition(s.con)
	e1:SetCost(s.cost)
	e1:SetTarget(s.tg)
	e1:SetOperation(s.op)
	c:RegisterEffect(e1)
end
function s.con(e,tp,eg,ep,ev,re,r,rp)
	return Duel.GetFlagEffect(tp,id)>0 and Duel.GetFlagEffect(tp,id+1)>0 and Duel.GetFlagEffect(tp,id+2)>0
end
function s.cfilter(c)
	return c:IsCode(33344455) and c:IsFaceup() and c:IsAbleToGraveAsCost()
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_MZONE,0,1,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
	local sg=Duel.SelectMatchingCard(tp,s.cfilter,tp,LOCATION_MZONE,0,1,1,nil)
	if #sg>0 then
		Duel.SendtoGrave(sg,REASON_EFFECT)
	end
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)>0 and Duel.GetFieldGroupCount(tp,0,LOCATION_DECK)>0 end
end
function s.op(e,tp,eg,ep,ev,re,r,rp)
	local g1=Duel.GetFieldGroup(tp,LOCATION_DECK,0)
	local g2=Duel.GetFieldGroup(tp,0,LOCATION_DECK)
	if #g1==0 or #g2==0 then return end
	local max=16
	if #g1<16 then max=#g1 end
	if #g1>#g2 then max=#g2 end
	local t={}
	for i=1,max do
		t[i]=i
	end
	Duel.Hint(HINT_SELECTMSG,tp,aux.Stringid(id,0))
	local ac=Duel.AnnounceNumber(tp,table.unpack(t))
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_OPERATECARD)
	local sg1=g1:Select(tp,ac,ac,nil)
	if #sg1>0 then
		local sg2=g2:RandomSelect(tp,#sg1)
		if #sg2>0 then
			Duel.SendtoDeck(sg1,1-tp,2,REASON_EFFECT)
			Duel.SendtoDeck(sg2,tp,2,REASON_EFFECT)
			local e1=Effect.CreateEffect(e:GetHandler())
			e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
			e1:SetCode(EVENT_PHASE+PHASE_END)
			e1:SetOperation(s.retop)
			e1:SetReset(EVENT_PHASE+PHASE_END)
			Duel.RegisterEffect(e1,tp)
		end
	end
end
function s.rfilter(c,tp)
	return c:GetOwner()==tp
end
function s.retop(e,tp,eg,ep,ev,re,r,rp)
	local g1=Duel.GetMatchingGroup(s.rfilter,tp,LOCATION_DECK,0,nil,1-tp)
	local g2=Duel.GetMatchingGroup(s.rfilter,tp,0,LOCATION_DECK,nil,tp)
	g1:Merge(g2)
	if #g1>0 then
		Duel.SendtoDeck(g1,nil,2,REASON_EFFECT)
	end
	e:Reset()
end