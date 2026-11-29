--数据回收协议
local s,id,o=GetID()
function s.initial_effect(c)
	--Activate
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_ACTIVATE)
	e0:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e0)

	--① 加入手卡时适用：放置到魔法陷阱区，非抽卡加入的场合可以抽1张
	if not s.global_check then
		s.global_check=true
		local ge1=Effect.CreateEffect(c)
		ge1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		ge1:SetCode(EVENT_TO_HAND)
		ge1:SetCondition(s.athcon)
		ge1:SetOperation(s.athop)
		Duel.RegisterEffect(ge1,0)
	end
	--② 场上表侧表示存在期间：主要阶段以外连接召唤时抽1张
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCondition(s.lkcon)
	e2:SetOperation(s.lkop)
	c:RegisterEffect(e2)
	--② 本回合曾表侧表示存在过的场合，离场后仍适用到回合结束
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e3:SetCode(EVENT_LEAVE_FIELD)
	e3:SetCondition(s.lvcon)
	e3:SetOperation(s.lvop)
	c:RegisterEffect(e3)
end
function s.hfilter(c)
	return c:IsCode(id) and c:IsLocation(LOCATION_HAND)
end
function s.athcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(s.hfilter,1,nil)
end
function s.athop(e,tp,eg,ep,ev,re,r,rp)
	local g=eg:Filter(s.hfilter,nil)
	local tc=g:GetFirst()
	Duel.Hint(HINT_CARD,0,id)
	while tc do
		local p=tc:GetControler()
		if Duel.GetLocationCount(p,LOCATION_SZONE)>0 and Duel.SelectYesNo(p,aux.Stringid(id,0)) then
			Duel.MoveToField(tc,p,p,LOCATION_SZONE,POS_FACEUP,true)
			if (r&REASON_DRAW)==0 and Duel.SelectYesNo(p,aux.Stringid(id,1)) then
				Duel.Draw(p,1,REASON_EFFECT)
			end
		end
		tc=g:GetNext()
	end
end
function s.lkfilter(c)
	return c:IsSummonType(SUMMON_TYPE_LINK)
end
function s.lkcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local g=eg:Filter(s.lkfilter,nil)
	return g:GetCount()>0 and g:GetFirst():GetControler()==c:GetControler() and not Duel.IsMainPhase()
end
function s.lkop(e,tp,eg,ep,ev,re,r,rp)
	local p=e:GetHandler():GetControler()
	Duel.Hint(HINT_CARD,0,id)
	if Duel.SelectYesNo(p,aux.Stringid(id,2)) then
		Duel.Draw(p,1,REASON_EFFECT)
	end
end
function s.lvcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsPreviousLocation(LOCATION_SZONE) and c:IsPreviousPosition(POS_FACEUP)
end
function s.lvop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:GetFlagEffect(id)~=0 then return end
	c:RegisterFlagEffect(id,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,0,1)
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCondition(s.lkcon)
	e1:SetOperation(s.lkop)
	e1:SetReset(RESET_PHASE+PHASE_END)
	Duel.RegisterEffect(e1,c:GetControler())
end
