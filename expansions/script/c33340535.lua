local s,id=GetID()
function s.initial_effect(c)
	aux.AddCodeList(c,33344455)
	aux.EnableChangeCode(c,id-5,LOCATION_HAND+LOCATION_DECK+LOCATION_GRAVE+LOCATION_REMOVED)

	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TOGRAVE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id)
	e1:SetCost(s.cost)
	e1:SetTarget(s.target)
	e1:SetOperation(s.operation)
	c:RegisterEffect(e1)
end

local CODE_DELPHINIUM = 33344455

-- Cost过滤器：魔法师族，且能作为Cost送去墓地
function s.cfilter(c)
	return c:IsRace(RACE_SPELLCASTER) and c:IsAbleToGraveAsCost()
end

-- 特殊召唤过滤器
function s.spfilter(c,e,tp)
	return c:IsCode(CODE_DELPHINIUM) and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_LINK,tp,false,false)
end

-- 辅助过滤器2：检查第二张卡是否能和第一张卡(c1)配合腾出格子
function s.cost_filter2(c,tp,c1,sc)
	local g=Group.FromCards(c,c1)
	-- 核心逻辑：传入g作为第三个参数，模拟这两张卡离场后的格子情况
	return Duel.GetLocationCountFromEx(tp,tp,g,sc)>0
end

-- 辅助过滤器1：检查第一张卡是否存在合法的搭档
function s.cost_filter1(c,tp,mg,sc)
	return mg:IsExists(s.cost_filter2,1,c,tp,c,sc)
end

function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 预先获取要特召的怪兽，用于判断格子
	local sc=Duel.GetFirstMatchingCard(s.spfilter,tp,LOCATION_EXTRA,0,nil,e,tp)
	
	if chk==0 then
		if not sc then return false end
		local mg=Duel.GetMatchingGroup(s.cfilter,tp,LOCATION_MZONE,0,nil)
		-- 检查是否存在一对合法的Cost
		return mg:IsExists(s.cost_filter1,1,nil,tp,mg,sc)
	end
	
	local mg=Duel.GetMatchingGroup(s.cfilter,tp,LOCATION_MZONE,0,nil)
	
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
	-- 选择第一张卡：必须保证它能找到另一张卡配合腾出格子
	local g1=mg:FilterSelect(tp,s.cost_filter1,1,1,nil,tp,mg,sc)
	local tc1=g1:GetFirst()
	
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
	-- 选择第二张卡：必须和第一张卡配合腾出格子
	local g2=mg:FilterSelect(tp,s.cost_filter2,1,1,tc1,tp,tc1,sc)
	g1:Merge(g2)
	
	-- 检查Cost中是否包含「再绽的蓝翠雀」
	if g1:IsExists(Card.IsCode,1,nil,CODE_DELPHINIUM) then
		e:SetLabel(1)
	else
		e:SetLabel(0)
	end

	Duel.SendtoGrave(g1,REASON_COST)
end

function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		-- 这里的逻辑和Cost的chk==0完全一致
		-- 必须在这里也模拟Cost离场，否则系统会认为格子不够而无法发动
		local sc=Duel.GetFirstMatchingCard(s.spfilter,tp,LOCATION_EXTRA,0,nil,e,tp)
		if not sc then return false end
		local mg=Duel.GetMatchingGroup(s.cfilter,tp,LOCATION_MZONE,0,nil)
		return mg:IsExists(s.cost_filter1,1,nil,tp,mg,sc)
	end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end

-- 墓地苏生过滤器
function s.gyfilter(c,e,tp)
	return aux.IsCodeListed(c,CODE_DELPHINIUM) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end

function s.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 处理时，Cost已经送墓，直接检查格子即可
	if Duel.GetLocationCountFromEx(tp)<=0 then return end

	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local tc=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_EXTRA,0,1,1,nil,e,tp):GetFirst()

	if tc and Duel.SpecialSummon(tc,SUMMON_TYPE_LINK,tp,tp,false,false,POS_FACEUP)>0 then
		tc:CompleteProcedure() -- 标记为正规召唤
		
		-- 2. 检查是否满足追加效果条件 (Label为1)
		if e:GetLabel()==1 then
			local g1=Duel.GetMatchingGroup(nil,tp,LOCATION_ONFIELD,0,aux.ExceptThisCard(e))
			local g2=Duel.GetMatchingGroup(nil,tp,0,LOCATION_ONFIELD,nil)
			
			if #g1>0 and #g2>0 and Duel.SelectYesNo(tp,aux.Stringid(id,1)) then
				Duel.BreakEffect()
				
				Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
				local sg1=g1:Select(tp,1,1,nil)
				
				Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
				local sg2=g2:Select(tp,1,1,nil)
				
				sg1:Merge(sg2)
				
				if Duel.SendtoGrave(sg1,REASON_EFFECT)>0 then
					local mg=Duel.GetMatchingGroup(s.gyfilter,tp,LOCATION_GRAVE,0,nil,e,tp)
					if #mg>0 and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 
						and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then
						Duel.BreakEffect()
						Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
						local smg=mg:Select(tp,1,1,nil)
						Duel.SpecialSummon(smg,0,tp,tp,false,false,POS_FACEUP)
					end
				end
			end
		end
	end
end
