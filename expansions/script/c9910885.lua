--共生试验体 棘冠邪母
function c9910885.initial_effect(c)
	aux.AddCodeList(c,9910871)
	--fusion material
	c:EnableReviveLimit()
	aux.AddFusionProcFunRep(c,c9910885.ffilter,3,true)
	--spsummon condition
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e0:SetCode(EFFECT_SPSUMMON_CONDITION)
	e0:SetValue(c9910885.splimit)
	c:RegisterEffect(e0)
	--atk & def
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetCode(EFFECT_UPDATE_ATTACK)
	e1:SetRange(LOCATION_MZONE)
	e1:SetValue(c9910885.atkval)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EFFECT_UPDATE_DEFENSE)
	c:RegisterEffect(e2)
	--remove
	local e3=Effect.CreateEffect(c)
	e3:SetCategory(CATEGORY_REMOVE)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_CHAINING)
	e3:SetProperty(EFFECT_FLAG_NO_TURN_RESET)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1)
	e3:SetCondition(c9910885.rmcon)
	e3:SetTarget(c9910885.rmtg)
	e3:SetOperation(c9910885.rmop)
	c:RegisterEffect(e3)
end
function c9910885.ffilter(c,fc,sub,mg,sg)
	return not sg or sg:FilterCount(aux.TRUE,c)==0 or not sg:IsExists(Card.IsRace,1,c,c:GetRace())
end
function c9910885.splimit(e,se,sp,st)
	return st&SUMMON_TYPE_FUSION~=SUMMON_TYPE_FUSION or (se and se:GetHandler():IsCode(9910871))
end
function c9910885.atkfilter(c)
	return c:IsFaceup() and c:GetRace()~=0
end
function c9910885.atkval(e,c)
	local g=Duel.GetMatchingGroup(c9910885.atkfilter,c:GetControler(),LOCATION_MZONE,LOCATION_MZONE,nil)
	local ct=g:GetClassCount(Card.GetRace)
	return ct*200
end
function c9910885.rmcon(e,tp,eg,ep,ev,re,r,rp)
	return rp==1-tp
end
function c9910885.rmfilter(c)
	return c:IsFacedown() and c:IsAbleToRemove()
end
function c9910885.rmtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(c9910885.rmfilter,tp,0,LOCATION_EXTRA,2,nil) end
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,2,1-tp,LOCATION_EXTRA)
	e:GetHandler():RegisterFlagEffect(0,RESET_EVENT+RESETS_STANDARD,EFFECT_FLAG_CLIENT_HINT,1,0,aux.Stringid(9910885,0))
end
function c9910885.rmop(e,tp,eg,ep,ev,re,r,rp)
	local g=Duel.GetMatchingGroup(c9910885.rmfilter,tp,0,LOCATION_EXTRA,nil)
	if g:GetCount()>1 then
		local sg=g:RandomSelect(tp,2)
		local c=e:GetHandler()
		local fid=c:GetFieldID()
		if Duel.Remove(sg,POS_FACEUP,REASON_EFFECT+REASON_TEMPORARY)~=0 then
			local og=Duel.GetOperatedGroup()
			for oc in aux.Next(og) do
				oc:RegisterFlagEffect(9910885,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,EFFECT_FLAG_CLIENT_HINT,2,fid,aux.Stringid(9910885,1))
			end
			og:KeepAlive()
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
			e1:SetCode(EVENT_PHASE+PHASE_END)
			e1:SetReset(RESET_PHASE+PHASE_END,2)
			e1:SetLabel(fid,Duel.GetTurnCount())
			e1:SetLabelObject(og)
			e1:SetCountLimit(1)
			e1:SetCondition(c9910885.retcon)
			e1:SetOperation(c9910885.retop)
			Duel.RegisterEffect(e1,tp)
		end
	end
end
function c9910885.retfilter(c,fid)
	return c:GetFlagEffectLabel(9910885)==fid
end
function c9910885.retcon(e,tp,eg,ep,ev,re,r,rp)
	local g=e:GetLabelObject()
	local lab1,lab2=e:GetLabel()
	if not g:IsExists(c9910885.retfilter,1,nil,lab1) then
		g:DeleteGroup()
		e:Reset()
		return false
	else return Duel.GetTurnCount()~=lab2 end
end
function c9910885.retop(e,tp,eg,ep,ev,re,r,rp)
	local g=e:GetLabelObject()
	local lab1,lab2=e:GetLabel()
	local sg=g:Filter(c9910885.retfilter,nil,lab1)
	Duel.SendtoDeck(sg,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
	g:DeleteGroup()
end
