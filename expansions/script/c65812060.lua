--风起 旗猎猎
local s,id,o=GetID()
function s.initial_effect(c)
	aux.AddCodeList(c,65812000)
	--① 解放自身：这个回合自己对额外组怪兽的特招不受「不能特殊召唤」影响
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetRange(LOCATION_HAND+LOCATION_MZONE)
	e1:SetCondition(s.con1)
	e1:SetCost(s.cost1)
	e1:SetOperation(s.op1)
	c:RegisterEffect(e1)
	--② 场上的卡移动：墓地·除外的这张卡特招，那之后可用自身的方法特招1只怪兽
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_MOVE)
	e2:SetRange(LOCATION_GRAVE+LOCATION_REMOVED)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCondition(s.con2)
	e2:SetTarget(s.tg2)
	e2:SetOperation(s.op2)
	c:RegisterEffect(e2)
end

--①
--「大风起兮」或场地魔法：65812000 本身就是场地魔法，两个条件目前重合。
--注意这里只能用 IsCode/IsType 判断「场上那张卡是什么」，不能用 aux.IsCodeOrListed：
--本卡自己也被 AddCodeList 记为「大风起兮」，用 code_list 判断会把自己误认成大风起兮。
function s.fsfilter(c)
	return c:IsFaceup() and (c:IsCode(65812000) or c:IsType(TYPE_FIELD))
end
function s.con1(e,tp,eg,ep,ev,re,r,rp)
	return Duel.IsExistingMatchingCard(s.fsfilter,tp,LOCATION_FZONE+LOCATION_SZONE,0,1,nil)
end
function s.cost1(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsReleasable() end
	Duel.Release(e:GetHandler(),REASON_COST)
end
--记录已改写过的限制效果，避免重复包装
local hacked={}
function s.record_ok(eff)
	for _,v in ipairs(hacked) do
		if v==eff then return false end
	end
	return true
end
--把双方已登记的所有「不能特殊召唤」限制改写为：本回合自己特招额外组怪兽时放行
function s.hack_limit()
	for p=0,1 do
		local tab={Duel.IsPlayerAffectedByEffect(p,EFFECT_CANNOT_SPECIAL_SUMMON)}
		for _,eff in ipairs(tab) do
			local oldt=eff:GetTarget()
			if oldt and s.record_ok(eff) then
				table.insert(hacked,eff)
				eff:SetTarget(function(ne,nc,sump,sumtype,sumpos,toplayer,se)
					if nc and nc:IsLocation(LOCATION_EXTRA) then
						local sp=sump
						if not sp and nc then sp=nc:GetControler() end
						if sp and Duel.IsPlayerAffectedByEffect(sp,id) then
							return false
						end
					end
					return oldt(ne,nc,sump,sumtype,sumpos,toplayer,se)
				end)
			end
		end
	end
end
function s.adjustop(e,tp,eg,ep,ev,re,r,rp)
	s.hack_limit()
end
function s.op1(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(id)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetTargetRange(1,0)
	e1:SetReset(RESET_PHASE+PHASE_END)
	Duel.RegisterEffect(e1,tp)
	--本回合之后新出现的限制效果也要改写
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EVENT_ADJUST)
	e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e2:SetReset(RESET_PHASE+PHASE_END)
	e2:SetOperation(s.adjustop)
	Duel.RegisterEffect(e2,tp)
	s.hack_limit()
end

--②
function s.mvfilter(c)
	return c:IsPreviousLocation(LOCATION_ONFIELD) and c:IsLocation(LOCATION_ONFIELD)
		and (c:GetPreviousSequence()~=c:GetSequence() or c:GetPreviousControler()~=c:GetControler() or c:GetPreviousLocation()~=c:GetLocation())
end
function s.con2(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(s.mvfilter,1,nil)
end
function s.tg2(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return Duel.GetFlagEffect(tp,id+1)==0 and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
	local ph=Duel.GetCurrentPhase()
	if ph>PHASE_MAIN1 and ph<PHASE_MAIN2 then ph=PHASE_BATTLE end
	Duel.RegisterFlagEffect(tp,id+1,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+ph,EFFECT_FLAG_CLIENT_HINT,1,0,aux.Stringid(id,1))
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end
function s.scfilter(c)
	for _,sumtype in pairs({0,SUMMON_TYPE_FUSION,SUMMON_TYPE_SYNCHRO,SUMMON_TYPE_XYZ,SUMMON_TYPE_LINK,SUMMON_TYPE_SPECIAL,SUMMON_VALUE_SELF}) do
		if c:IsSpecialSummonable(sumtype) then return true end
	end
	return false
end
function s.op2(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	if not c:IsCanBeSpecialSummoned(e,0,tp,false,false) then return end
	if Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)==0 then return end
	--那之后，可以用自身的方法进行1只怪兽的特殊召唤
	local sg=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.scfilter),tp,0xff,0,nil)
	if #sg>0 and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
		local tc=sg:Select(tp,1,1,nil):GetFirst()
		if tc then
			for _,sumtype in pairs({0,SUMMON_TYPE_FUSION,SUMMON_TYPE_SYNCHRO,SUMMON_TYPE_XYZ,SUMMON_TYPE_LINK,SUMMON_TYPE_SPECIAL,SUMMON_VALUE_SELF}) do
				if tc:IsSpecialSummonable(sumtype) then
					Duel.SpecialSummonRule(tp,tc,sumtype)
					break
				end
			end
		end
	end
end
