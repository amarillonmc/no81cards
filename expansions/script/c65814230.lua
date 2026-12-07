--神之长子 高阶圣堂武士
local s,id,o=GetID()
function s.initial_effect(c)
	-- ① 自己·对方回合1次：从3个效果选1个发动；下个回合这张卡不能使用这个效果
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_DESTROY+CATEGORY_SPECIAL_SUMMON+CATEGORY_TOKEN+CATEGORY_FUSION_SUMMON)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1)
	e1:SetCondition(s.con)
	e1:SetTarget(s.tg)
	e1:SetOperation(s.op)
	c:RegisterEffect(e1)
end

-- 下个回合不能使用这个效果：标记 count=2 + label=下个回合数（官方 79415624 写法）
function s.con(e,tp,eg,ep,ev,re,r,rp)
	return Duel.GetTurnCount()~=e:GetHandler():GetFlagEffectLabel(id)
end

function s.monster(c,ec)
	return c:IsType(TYPE_MONSTER) and c~=ec
end

-- ●1 破坏：场上1只其他怪兽
function s.des_ok(e,tp)
	local c=e:GetHandler()
	return Duel.IsExistingMatchingCard(s.monster,tp,LOCATION_MZONE,LOCATION_MZONE,1,c,c)
end

-- ●2 幻象衍生物：场上1只其他怪兽 + 有空怪兽区 + 能特召衍生物
function s.tok_ok(e,tp)
	local c=e:GetHandler()
	return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and Duel.IsExistingMatchingCard(s.monster,tp,LOCATION_MZONE,LOCATION_MZONE,1,c,c)
		and Duel.IsPlayerCanSpecialSummonMonster(tp,65814231,0,TYPES_TOKEN_MONSTER,0,0,4,RACE_PSYCHIC,ATTRIBUTE_LIGHT)
end

-- ●3 融合：自己的手卡·场上·墓地的怪兽作为素材回到卡组，这张卡必须包含在内
function s.fmatfilter(c)
	return c:IsType(TYPE_MONSTER) and c:IsAbleToDeck()
end

function s.ffilter(c,e,tp,mg,gc,chkf)
	return c:IsType(TYPE_FUSION) and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION,tp,false,false)
		and c:CheckFusionMaterial(mg,gc,chkf)
end

function s.getmat(tp)
	return Duel.GetMatchingGroup(s.fmatfilter,tp,LOCATION_HAND+LOCATION_MZONE+LOCATION_GRAVE,0,nil)
end

function s.fus_ok(e,tp)
	local c=e:GetHandler()
	local mg=s.getmat(tp)
	if not mg:IsContains(c) then return false end
	return Duel.IsExistingMatchingCard(s.ffilter,tp,LOCATION_EXTRA,0,1,nil,e,tp,mg,c,tp)
end

function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return s.des_ok(e,tp) or s.tok_ok(e,tp) or s.fus_ok(e,tp)
	end
end

function s.op(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local opts,descs={},{}
	if s.des_ok(e,tp) then
		opts[#opts+1]=1
		descs[#descs+1]=aux.Stringid(id,1)
	end
	if s.tok_ok(e,tp) then
		opts[#opts+1]=2
		descs[#descs+1]=aux.Stringid(id,2)
	end
	if s.fus_ok(e,tp) then
		opts[#opts+1]=3
		descs[#descs+1]=aux.Stringid(id,3)
	end
	if #opts==0 then return end
	local op=opts[Duel.SelectOption(tp,table.unpack(descs))+1]
	-- 记录「下个回合不能使用」：本回合结束与下个回合结束时各减 1，label 记下下个回合数
	c:RegisterFlagEffect(id,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,0,2,Duel.GetTurnCount()+1)
	if op==1 then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
		local g=Duel.SelectMatchingCard(tp,s.monster,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,c,c)
		if g:GetCount()>0 then
			Duel.Destroy(g,REASON_EFFECT)
		end
	elseif op==2 then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)
		local g=Duel.SelectMatchingCard(tp,s.monster,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,c,c)
		local tc=g:GetFirst()
		if tc then
			s.tokop(e,tp,tc)
		end
	else
		s.fusop(e,tp)
	end
end

-- ●2 生成「幻象衍生物」并复制目标怪兽的卡名·攻守·种族·属性·等级/阶级/连接数值
function s.tokop(e,tp,tc)
	local c=e:GetHandler()
	local atk=tc:GetAttack()
	local def=tc:GetDefense()
	local lv=tc:GetLevel()
	local race=tc:GetRace()
	local att=tc:GetAttribute()
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0
		or not Duel.IsPlayerCanSpecialSummonMonster(tp,65814231,0,TYPES_TOKEN_MONSTER,atk,def,lv,race,att) then return end
	Duel.Hint(HINT_CARD,0,id)
	local token=Duel.CreateToken(tp,65814231)
	Duel.SpecialSummonStep(token,0,tp,tp,false,false,POS_FACEUP)
	aux.BecomeOriginalCode(token,tc)
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_SET_ATTACK)
	e1:SetValue(atk)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD-RESET_TOFIELD)
	token:RegisterEffect(e1)
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_SET_DEFENSE)
	e2:SetValue(def)
	e2:SetReset(RESET_EVENT+RESETS_STANDARD-RESET_TOFIELD)
	token:RegisterEffect(e2)
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE)
	e3:SetCode(EFFECT_CHANGE_RACE)
	e3:SetValue(race)
	token:RegisterEffect(e3)
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_SINGLE)
	e4:SetCode(EFFECT_CHANGE_ATTRIBUTE)
	e4:SetValue(att)
	token:RegisterEffect(e4)
	local e5=Effect.CreateEffect(c)
	e5:SetType(EFFECT_TYPE_SINGLE)
	if tc:IsType(TYPE_XYZ) then
		e5:SetCode(EFFECT_CHANGE_RANK)
		e5:SetValue(tc:GetRank())
	elseif tc:IsType(TYPE_LINK) then
		e5:SetCode(EFFECT_CHANGE_LEVEL)
		e5:SetValue(tc:GetLink())
	else
		e5:SetCode(EFFECT_CHANGE_LEVEL)
		e5:SetValue(lv)
	end
	token:RegisterEffect(e5)
	Duel.SpecialSummonComplete()
end

-- ●3 融合召唤：素材包含这张卡，回到卡组而不是送墓
function s.fusop(e,tp)
	local c=e:GetHandler()
	local chkf=tp
	local mg=s.getmat(tp)
	if not mg:IsContains(c) then return end
	local sg=Duel.GetMatchingGroup(s.ffilter,tp,LOCATION_EXTRA,0,nil,e,tp,mg,c,chkf)
	if sg:GetCount()<=0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local tc=sg:Select(tp,1,1,nil):GetFirst()
	if not tc then return end
	local mt=Duel.SelectFusionMaterial(tp,tc,mg,c,chkf)
	if not mt or mt:GetCount()==0 then return end
	Duel.Hint(HINT_CARD,0,id)
	tc:SetMaterial(mt)
	if mt:IsExists(Card.IsLocation,1,nil,LOCATION_MZONE) then
		Duel.HintSelection(mt:Filter(Card.IsLocation,nil,LOCATION_MZONE))
	end
	Duel.SendtoDeck(mt,nil,SEQ_DECKSHUFFLE,REASON_EFFECT+REASON_MATERIAL+REASON_FUSION)
	Duel.BreakEffect()
	Duel.SpecialSummon(tc,SUMMON_TYPE_FUSION,tp,tp,false,false,POS_FACEUP)
	tc:CompleteProcedure()
end
