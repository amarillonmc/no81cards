--汐宫九华
function c43990892.initial_effect(c)
	--aux.AddCodeList(c,43990899)
	--fusion material
	c:EnableReviveLimit()
	aux.AddFusionProcCode2(c,43990899,43990897,true,true)
	--spsummon condition
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e0:SetCode(EFFECT_SPSUMMON_CONDITION)
	e0:SetValue(aux.fuslimit)
	c:RegisterEffect(e0)
	--spsummon
	local se0=Effect.CreateEffect(c)
	se0:SetType(EFFECT_TYPE_FIELD)
	se0:SetCode(EFFECT_SPSUMMON_PROC)
	se0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	se0:SetRange(LOCATION_EXTRA)
	--se0:SetValue(SUMMON_TYPE_FUSION)
	se0:SetCondition(c43990892.sprcon)
	--se0:SetTarget(c43990892.sprtg)
	se0:SetOperation(c43990892.sprop)
	c:RegisterEffect(se0)
	--disable
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_DISABLE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetTargetRange(0,LOCATION_ONFIELD)
	e1:SetTarget(c43990892.distg)
	c:RegisterEffect(e1)
	--destroy
	local e2=Effect.CreateEffect(c)
	e2:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e2:SetCategory(CATEGORY_DESTROY)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(3)
	e2:SetTarget(c43990892.destg)
	e2:SetOperation(c43990892.desop)
	c:RegisterEffect(e2)
	--destroy and ...spsummon
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(43990892,2))
	e3:SetCategory(CATEGORY_DESTROY+CATEGORY_DAMAGE+CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_LEAVE_FIELD)
	e3:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
	e3:SetTarget(c43990892.damtg)
	e3:SetOperation(c43990892.damop)
	c:RegisterEffect(e3)
end
function c43990892.gcheck(mg,tp,fc)
	return Duel.GetLocationCountFromEx(tp,tp,mg,fc)>0
end
function c43990892.sprcon(e,c)
	if c==nil then return true end
	local tp=c:GetOwner()
	return Duel.IsCanRemoveCounter(tp,1,0,0x511,15,REASON_SPSUMMON) and Duel.GetLocationCountFromEx(tp,tp,nil,c)>0
end
function c43990892.sprop(e,tp,eg,ep,ev,re,r,rp,c)
	Duel.RemoveCounter(tp,1,0,0x511,15,REASON_SPSUMMON)
end
function c43990892.disfilter(c,tp)
	return aux.IsCodeListed(c,43990899) and c:IsControler(tp) and c:IsFaceup() and c:IsType(TYPE_SPELL+TYPE_TRAP)
end
function c43990892.distg(e,c)
	return c:GetColumnGroup():IsExists(c43990892.disfilter,1,nil,e:GetHandlerPlayer())
end
function c43990892.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	local g=Duel.GetMatchingGroup(c43990892.disfilter,tp,LOCATION_ONFIELD,0,nil,tp)
	if chk==0 then return e:GetHandler():GetFlagEffect(43990892)==0 and #g>0 end
	e:GetHandler():RegisterFlagEffect(43990892,RESET_CHAIN,0,1)
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
end
function c43990892.desop(e,tp,eg,ep,ev,re,r,rp)
	local g=Duel.GetMatchingGroup(c43990892.disfilter,tp,LOCATION_ONFIELD,0,nil,tp)
	if #g==0 then return end
	if #g>1 then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
		g=g:Select(tp,1,1,nil)
	end
	Duel.HintSelection(g)
	local cg=g:GetFirst():GetColumnGroup():Filter(Card.IsControler,nil,1-tp)
	if Duel.Destroy(g,REASON_EFFECT)==0 or #cg==0 then return end
	Duel.BreakEffect()
	Duel.Destroy(cg,REASON_EFFECT)
end
function c43990892.spfilter(c,e,tp,chk)
	return c:IsCode(43990899) and c:IsFaceupEx() and c:IsCanBeSpecialSummoned(e,0,tp,false,false) and (chk==0 or aux.NecroValleyFilter()(c))-- and Duel.GetLocationCountFromEx(tp,tp,nil,c)>0 and c:IsType(TYPE_MONSTER)
end
function c43990892.damtg(e,tp,eg,ep,ev,re,r,rp,chk)
	local g=Duel.GetFieldGroup(tp,0,LOCATION_ONFIELD)
	if chk==0 then return #g>0 and Duel.GetMZoneCount(tp)>0
		and Duel.IsExistingMatchingCard(c43990892.spfilter,tp,LOCATION_HAND+0x30,0,1,nil,e,tp,0)
	end--Duel.IsPlayerAffectedByEffect(tp,59822133)
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,#g,0,0)
	Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,#g*500)
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND+0x30)
end
function c43990892.damop(e,tp,eg,ep,ev,re,r,rp)
	local ct=Duel.Destroy(Duel.GetFieldGroup(tp,0,LOCATION_ONFIELD),REASON_EFFECT)
	if ct==0 or Duel.Damage(1-tp,ct*500,REASON_EFFECT)==0 or Duel.GetMZoneCount(tp)<=0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local sc=Duel.SelectMatchingCard(tp,c43990892.spfilter,tp,LOCATION_HAND+0x30,0,1,1,nil,e,tp,1):GetFirst()
	if sc then
		Duel.BreakEffect()
		Duel.SpecialSummon(sc,0,tp,tp,false,false,POS_FACEUP)
	end
end
