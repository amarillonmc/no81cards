-- 沉溺的罪人·索菲
--Duel.LoadScript("c.lua")
local cm,m,o=GetID()
function cm.initial_effect(c)
	aux.AddCodeList(c,60012325)
	c:EnableCounterPermit(0x624)

	aux.AddFusionProcFunRep2(c,cm.ffilter,1,2,true)

	--fusion type
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetProperty(EFFECT_FLAG_SINGLE_RANGE+EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE+EFFECT_FLAG_SET_AVAILABLE)
	e0:SetCode(EFFECT_ADD_TYPE)
	e0:SetRange(0xff)
	e0:SetValue(TYPE_FUSION)
	c:RegisterEffect(e0)

	--fusion
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,m)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e1:SetTarget(cm.target)
	e1:SetOperation(cm.activate)
	c:RegisterEffect(e1)

end

function cm.ffilter(c,fc,sub,mg,sg)
	return c:IsFusionType(TYPE_MONSTER) and (not sg or cm.mmm(sg))
end

function cm.mmm(g)
	if #g==2 then return true
	elseif #g==1 and aux.IsCodeListed(g:GetFirst(),60012325) then return true 
	else return end
end

function cm.filter0(c)
	return c:IsType(TYPE_MONSTER) and c:IsCanBeFusionMaterial() and c:IsAbleToGrave()
end
function cm.filter1(c,e)
	return c:IsType(TYPE_MONSTER) and c:IsCanBeFusionMaterial() and c:IsAbleToGrave() and not c:IsImmuneToEffect(e)
end
function cm.target(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if not c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION,tp,false,false) then return end
	if chk==0 then
		local mf=nil
		local chkf=tp
		local mg=Duel.GetMatchingGroup(cm.filter0,tp,LOCATION_HAND+LOCATION_MZONE,0,nil)
		if 1==1 then
			local ce=Duel.GetChainMaterial(tp)
			if ce~=nil then
				local fgroup=ce:GetTarget()
				local mg3=fgroup(ce,e,tp)
				mf=ce:GetValue()
			end
		end
		if c:CheckFusionMaterial(mg,mf,chkf) then return Group.FromCards(c) else return end
	end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK+LOCATION_GRAVE)
	Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,1,tp,LOCATION_HAND+LOCATION_GRAVE+LOCATION_MZONE)
end

function cm.activate(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local chkf=tp
	local mg=Duel.GetMatchingGroup(aux.NecroValleyFilter(cm.filter1),tp,LOCATION_HAND+LOCATION_MZONE,0,nil,e)
	local ce=Duel.GetChainMaterial(tp)
	local mf,fgroup,mg3=nil
	if ce then
		mf=ce:GetValue()
		fgroup=ce:GetTarget()
		mg3=fgroup(ce,e,tp)
	end
	if c and c:IsRelateToEffect(e) and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION,tp,false,false) and c:CheckFusionMaterial(mg,mf,chkf) then
		if ce and Duel.SelectYesNo(tp,ce:GetDescription()) then
			local mat2=Duel.SelectFusionMaterial(tp,c,mg3,nil,chkf)
			local fop=ce:GetOperation()
			fop(ce,e,tp,c,mat2)
		else
			local mat=Duel.SelectFusionMaterial(tp,c,mg,nil,chkf)
			c:SetMaterial(mat)
			if mat:IsExists(Card.IsFacedown,1,nil) then
				local cg=mat:Filter(Card.IsFacedown,nil)
				Duel.ConfirmCards(1-tp,cg)
			end
			Duel.SendtoGrave(mat,REASON_EFFECT)
			Duel.BreakEffect()
			Duel.SpecialSummon(c,SUMMON_TYPE_FUSION,tp,tp,false,false,POS_FACEUP)
		end
		c:CompleteProcedure()
	end
end