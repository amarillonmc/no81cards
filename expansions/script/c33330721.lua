--残霞叠光
--c33330721
local s,id,o=GetID()
function s.initial_effect(c)
	--①：速攻魔法。从以下效果中选1个发动
	--   ●以自己场上1只超量怪兽为对象，那只怪兽的2倍阶级的1只「残霞」超量怪兽
	--     在作为对象的怪兽上面重叠当作超量召唤从额外卡组特殊召唤
	--   ●自己手卡·场上的怪兽当作融合素材除外，把1只「残霞」融合怪兽融合召唤
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_REMOVE+CATEGORY_SPECIAL_SUMMON+CATEGORY_FUSION_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	--②：把墓地的这张卡除外，以自己墓地·被除外的最多3张「残霞」卡为对象才能发动。
	--    那些卡回到卡组，自己回复那个数量×200基本分
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,6))
	e2:SetCategory(CATEGORY_TODECK+CATEGORY_RECOVER)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,id+10000)
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(s.rmtg)
	e2:SetOperation(s.rmop)
	c:RegisterEffect(e2)
end
--效果选择（aux.SelectFromOptions 缺失时的兜底）
function s.selectop(tp,b1,str1,b2,str2)
	if aux.SelectFromOptions then
		return aux.SelectFromOptions(tp,{b1,str1,1},{b2,str2,2})
	end
	if b1 and b2 then
		return Duel.SelectOption(tp,str1,str2)+1
	elseif b1 then
		Duel.SelectOption(tp,str1)
		return 1
	else
		Duel.SelectOption(tp,str2)
		return 2
	end
end
--①：选择要发动的效果
function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then
		return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_MZONE) and s.xyfilter(chkc,e,tp)
	end
	local b1=Duel.IsExistingTarget(s.xyfilter,tp,LOCATION_MZONE,0,1,nil,e,tp)
	local b2=s.fustg(e,tp,eg,ep,ev,re,r,rp,0)
	if chk==0 then return b1 or b2 end
	local op=0
	if b1 or b2 then
		op=s.selectop(tp,b1,aux.Stringid(id,1),b2,aux.Stringid(id,2))
	end
	e:SetLabel(op)
	if op==1 then
		Duel.Hint(HINT_SELECTMSG,tp,aux.Stringid(id,3))
		Duel.SelectTarget(tp,s.xyfilter,tp,LOCATION_MZONE,0,1,1,nil,e,tp)
		Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
	elseif op==2 then
		s.fustg(e,tp,eg,ep,ev,re,r,rp,1)
	end
end
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	local op=e:GetLabel()
	if op==1 then
		s.xyop(e,tp,eg,ep,ev,re,r,rp)
	elseif op==2 then
		s.fusop(e,tp,eg,ep,ev,re,r,rp)
	end
end
--●「残霞」超量怪兽：在对象怪兽上面重叠当作超量召唤
--（写法参照官方「升阶魔法-幻影骑士团的出击」c3298689）
function s.xyfilter(c,e,tp)
	local rk=c:GetRank()
	return c:IsFaceup() and c:IsType(TYPE_XYZ) and rk>0
		and aux.MustMaterialCheck(c,tp,EFFECT_MUST_BE_XMATERIAL)
		and Duel.IsExistingMatchingCard(s.xyfilter2,tp,LOCATION_EXTRA,0,1,nil,e,tp,c,rk*2)
end
function s.xyfilter2(c,e,tp,mc,rk)
	return c:IsSetCard(0x555) and c:IsType(TYPE_XYZ) and c:GetRank()==rk
		and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_XYZ,tp,false,false)
		and mc:IsCanBeXyzMaterial(c)
		and Duel.GetLocationCountFromEx(tp,tp,mc,c)>0
end
function s.xyop(e,tp,eg,ep,ev,re,r,rp)
	local tc=Duel.GetFirstTarget()
	if not tc or not tc:IsRelateToEffect(e) or tc:IsFacedown() or tc:IsImmuneToEffect(e) then return end
	if not tc:IsType(TYPE_XYZ) then return end
	if not aux.MustMaterialCheck(tc,tp,EFFECT_MUST_BE_XMATERIAL) then return end
	local rk=tc:GetRank()
	Duel.Hint(HINT_SELECTMSG,tp,aux.Stringid(id,4))
	local sc=Duel.SelectMatchingCard(tp,s.xyfilter2,tp,LOCATION_EXTRA,0,1,1,nil,e,tp,tc,rk*2):GetFirst()
	if not sc then return end
	--把对象怪兽原有的超量素材转移给新怪兽，再把对象怪兽自身在下面重叠作为超量素材
	local mg=tc:GetOverlayGroup()
	if mg:GetCount()>0 then
		Duel.Overlay(sc,mg)
	end
	sc:SetMaterial(Group.FromCards(tc))
	Duel.Overlay(sc,Group.FromCards(tc))
	Duel.SpecialSummon(sc,SUMMON_TYPE_XYZ,tp,tp,false,false,POS_FACEUP)
	sc:CompleteProcedure()
end
--●融合素材：自己手卡·场上的怪兽（需可除外、且不受本效果影响）
function s.fusmat(c,e)
	return (c:IsLocation(LOCATION_HAND) or c:IsLocation(LOCATION_MZONE))
		and c:IsAbleToRemove() and not c:IsImmuneToEffect(e)
end
--●融合怪兽候选：「残霞」融合怪兽（gc 传 nil：素材不要求包含这张卡）
function s.fusfilter(c,e,tp,m,f,chkf)
	return c:IsSetCard(0x555) and c:IsType(TYPE_FUSION) and (not f or f(c))
		and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION,tp,false,false)
		and c:CheckFusionMaterial(m,nil,chkf)
end
function s.fustg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		local chkf=tp
		local mg=Duel.GetFusionMaterial(tp):Filter(s.fusmat,nil,e)
		local res=Duel.IsExistingMatchingCard(s.fusfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp,mg,nil,chkf)
		if not res then
			local ce=Duel.GetChainMaterial(tp)
			if ce~=nil then
				local fgroup=ce:GetTarget()
				local mg2=fgroup(ce,e,tp)
				local mf=ce:GetValue()
				res=Duel.IsExistingMatchingCard(s.fusfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp,mg2,mf,chkf)
			end
		end
		return res
	end
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,tp,LOCATION_HAND+LOCATION_MZONE)
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
function s.fusop(e,tp,eg,ep,ev,re,r,rp)
	local chkf=tp
	local mg=Duel.GetFusionMaterial(tp):Filter(s.fusmat,nil,e)
	local sg=Duel.GetMatchingGroup(s.fusfilter,tp,LOCATION_EXTRA,0,nil,e,tp,mg,nil,chkf)
	local mg2=nil
	local sg2=nil
	local ce=Duel.GetChainMaterial(tp)
	if ce~=nil then
		local fgroup=ce:GetTarget()
		mg2=fgroup(ce,e,tp)
		local mf=ce:GetValue()
		sg2=Duel.GetMatchingGroup(s.fusfilter,tp,LOCATION_EXTRA,0,nil,e,tp,mg2,mf,chkf)
	end
	if sg:GetCount()==0 and (sg2==nil or sg2:GetCount()==0) then return end
	local all=sg:Clone()
	if sg2 then all:Merge(sg2) end
	Duel.Hint(HINT_SELECTMSG,tp,aux.Stringid(id,5))
	local tc=all:Select(tp,1,1,nil):GetFirst()
	if not tc then return end
	if sg:IsContains(tc) and (sg2==nil or not sg2:IsContains(tc) or not Duel.SelectYesNo(tp,ce:GetDescription())) then
		local mat=Duel.SelectFusionMaterial(tp,tc,mg,nil,chkf)
		if mat:GetCount()>0 then
			tc:SetMaterial(mat)
			Duel.Remove(mat,POS_FACEUP,REASON_EFFECT+REASON_MATERIAL+REASON_FUSION)
			Duel.BreakEffect()
			Duel.SpecialSummon(tc,SUMMON_TYPE_FUSION,tp,tp,false,false,POS_FACEUP)
			tc:CompleteProcedure()
		end
	else
		local mat2=Duel.SelectFusionMaterial(tp,tc,mg2,nil,chkf)
		local fop=ce:GetOperation()
		fop(ce,e,tp,tc,mat2)
	end
end
--②：自己墓地·表侧除外的「残霞」卡
function s.rmfilter(c,e)
	return c:IsSetCard(0x555) and c:IsFaceupEx() and c:IsAbleToDeck()
end
function s.rmtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then
		return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_GRAVE+LOCATION_REMOVED) and s.rmfilter(chkc,e)
	end
	if chk==0 then
		return Duel.IsExistingTarget(s.rmfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil,e)
	end
	Duel.Hint(HINT_SELECTMSG,tp,aux.Stringid(id,7))
	local g=Duel.SelectTarget(tp,s.rmfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,3,nil,e)
	Duel.SetOperationInfo(0,CATEGORY_TODECK,g,g:GetCount(),tp,LOCATION_GRAVE+LOCATION_REMOVED)
	Duel.SetOperationInfo(0,CATEGORY_RECOVER,nil,g:GetCount(),tp,g:GetCount()*200)
end
function s.rmop(e,tp,eg,ep,ev,re,r,rp)
	local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS)
	if g then
		g=g:Filter(Card.IsRelateToEffect,nil,e)
	end
	if g and g:GetCount()>0 then
		local ct=Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
		if ct>0 then
			Duel.Recover(tp,ct*200,REASON_EFFECT)
		end
	end
end
