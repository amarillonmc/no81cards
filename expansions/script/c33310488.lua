--织巢之眼 命指护父
--c33310488（超量怪兽，在规则上也持有「织巢之眼 命指护父」(c33310461)这个卡名）
local s,id=GetID()

local CARD_LINK_EYE=33310461	--持有这个卡名的连接怪兽
local COUNTER_HEAT=0xc559	--预知眼-过热指示物
local HEAT_LIMIT=30
--数值变化的持续时间（现在：离场·里侧表示时重置）
--如果要改成“直到回合结束时”，改为 RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END
local RESET_STAT=RESET_EVENT+RESETS_STANDARD

s.VHisc_WEAVENEST=true
s.VHisc_MINGZHI=true
s.listed_series={SET_WEAVENEST}

function s.initial_effect(c)
	--超量召唤手续：8星怪兽×2
	aux.AddXyzProcedure(c,nil,8,2)
	--预知眼-过热指示物
	c:EnableCounterPermit(COUNTER_HEAT)
	c:SetCounterLimit(COUNTER_HEAT,HEAT_LIMIT)

	--①：自己·对方的准备阶段发动，在这张卡上放置10个预知眼-过热指示物（最多30个）
	--（已放置30个的场合，作为代替让这张卡回到额外卡组）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_COUNTER+CATEGORY_TODECK+CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e1:SetCode(EVENT_PHASE+PHASE_STANDBY)
	e1:SetRange(LOCATION_MZONE)
	e1:SetTarget(s.httg)
	e1:SetOperation(s.htop)
	c:RegisterEffect(e1)

	--②：攻击力上升这张卡上放置的预知眼-过热指示物数量×100，守备力下降那个相同数值
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e2:SetCode(EFFECT_UPDATE_ATTACK)
	e2:SetRange(LOCATION_MZONE)
	e2:SetValue(s.atkval)
	c:RegisterEffect(e2)
	local e3=e2:Clone()
	e3:SetCode(EFFECT_UPDATE_DEFENSE)
	e3:SetValue(s.defval)
	c:RegisterEffect(e3)

	--③：持有这个卡名的连接怪兽作为超量素材的场合，
	--这张卡效果的发动以及发动的效果不会被无效化
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_SINGLE)
	e4:SetCode(EFFECT_CANNOT_INACTIVATE)
	e4:SetValue(s.chainfilter)
	c:RegisterEffect(e4)
	local e5=Effect.CreateEffect(c)
	e5:SetType(EFFECT_TYPE_SINGLE)
	e5:SetCode(EFFECT_CANNOT_DISEFFECT)
	e5:SetValue(s.chainfilter)
	c:RegisterEffect(e5)

	--●：1回合1次，以场上1只怪兽为对象才能发动。投掷5枚硬币，
	--那只怪兽的攻击力·守备力下降1000+那个为正的数量×500的数值。
	--这个效果在对方回合也能发动。
	local e6=Effect.CreateEffect(c)
	e6:SetDescription(aux.Stringid(id,1))
	e6:SetCategory(CATEGORY_ATKCHANGE+CATEGORY_DEFCHANGE+CATEGORY_TOGRAVE)
	e6:SetType(EFFECT_TYPE_QUICK_O)
	e6:SetCode(EVENT_FREE_CHAIN)
	e6:SetRange(LOCATION_MZONE)
	e6:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e6:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_MAIN_END)
	e6:SetCountLimit(1)
	e6:SetCondition(s.matcon)
	e6:SetTarget(s.cointg)
	e6:SetOperation(s.coinop)
	c:RegisterEffect(e6)

	--●：这张卡被破坏的场合，可以作为代替把这张卡持有的1个超量素材破坏
	local e7=Effect.CreateEffect(c)
	e7:SetType(EFFECT_TYPE_CONTINUOUS+EFFECT_TYPE_SINGLE)
	e7:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e7:SetRange(LOCATION_MZONE)
	e7:SetCode(EFFECT_DESTROY_REPLACE)
	e7:SetTarget(s.reptg)
	c:RegisterEffect(e7)
end

--超量素材里的「这个卡名的连接怪兽」
function s.lmfilter(c)
	return c:IsType(TYPE_LINK) and (c:IsCode(CARD_LINK_EYE) or c.alias==CARD_LINK_EYE)
end

function s.hasmat(c)
	if not c then return false end
	return c:GetOverlayGroup():IsExists(s.lmfilter,1,nil)
end

function s.matcon(e,tp,eg,ep,ev,re,r,rp)
	return s.hasmat(e:GetHandler())
end

--==================== ① ====================
--从墓地特殊召唤的「持有这个卡名的1只连接怪兽」
function s.spfilter(c,e,tp)
	return s.lmfilter(c) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end

function s.httg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	local c=e:GetHandler()
	if c:GetCounter(COUNTER_HEAT)>=HEAT_LIMIT then
		--作为代替让这张卡回到额外卡组
		Duel.SetOperationInfo(0,CATEGORY_TODECK,c,1,0,0)
		local g=Duel.GetMatchingGroup(s.spfilter,tp,LOCATION_GRAVE,0,nil,e,tp)
		if #g>0 then
			Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,tp,LOCATION_GRAVE)
		end
	else
		Duel.SetOperationInfo(0,CATEGORY_COUNTER,nil,1,0,COUNTER_HEAT)
	end
end

function s.htop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) or not c:IsFaceup() then return end
	local ct=c:GetCounter(COUNTER_HEAT)
	if ct<HEAT_LIMIT then
		--放置10个预知眼-过热指示物（最多30个）
		local num=math.min(10,HEAT_LIMIT-ct)
		if c:IsCanAddCounter(COUNTER_HEAT,num) then
			c:AddCounter(COUNTER_HEAT,num)
		end
		return
	end
	--这张卡已是有30个指示物放置的场合，作为代替让这张卡回到额外卡组
	local p=c:GetControler()
	if Duel.SendtoDeck(c,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)==0 then return end
	--那之后，可以再从墓地把这个卡名的1只连接怪兽特殊召唤
	if Duel.GetLocationCount(p,LOCATION_MZONE)<=0 then return end
	local g=Duel.GetMatchingGroup(s.spfilter,p,LOCATION_GRAVE,0,nil,e,p)
	if #g==0 then return end
	if not Duel.SelectYesNo(p,aux.Stringid(id,2)) then return end
	Duel.BreakEffect()
	Duel.Hint(HINT_SELECTMSG,p,HINTMSG_SPSUMMON)
	local sg=g:Select(p,1,1,nil)
	if #sg>0 then
		Duel.SpecialSummon(sg,0,p,p,false,false,POS_FACEUP)
	end
end

--==================== ② ====================
function s.atkval(e,c)
	return c:GetCounter(COUNTER_HEAT)*100
end

function s.defval(e,c)
	return -c:GetCounter(COUNTER_HEAT)*100
end

--==================== ③：不会被无效化 ====================
function s.chainfilter(e,chainc)
	local c=e:GetHandler()
	return chainc:GetHandler()==c and s.hasmat(c)
end

--==================== ●：硬币的攻守下降 ====================
function s.cointg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsFaceup() end
	if chk==0 then return Duel.IsExistingTarget(Card.IsFaceup,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
	local g=Duel.SelectTarget(tp,Card.IsFaceup,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
	Duel.SetOperationInfo(0,CATEGORY_ATKCHANGE,g,1,0,0)
	Duel.SetOperationInfo(0,CATEGORY_DEFCHANGE,g,1,0,0)
end

function s.coinop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local tc=Duel.GetFirstTarget()
	if not tc or not tc:IsRelateToEffect(e) or not tc:IsFaceup() then return end
	--投掷5枚硬币
	local r1,r2,r3,r4,r5=Duel.TossCoin(tp,5)
	local ct=r1+r2+r3+r4+r5
	local val=1000+ct*500
	local predef=tc:GetDefense()
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_UPDATE_ATTACK)
	e1:SetValue(-val)
	e1:SetReset(RESET_STAT)
	tc:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EFFECT_UPDATE_DEFENSE)
	tc:RegisterEffect(e2)
	--那之后，对方必须把那只守备力为0或没有因为这个效果改变守备力的怪兽送去墓地
	if not tc:IsRelateToEffect(e) or not tc:IsFaceup() then return end
	local nowdef=tc:GetDefense()
	if nowdef<=0 or nowdef==predef  then
		Duel.BreakEffect()
		Duel.SendtoGrave(tc,REASON_RULE,1-tp)
	end
end

--==================== ●：破坏代替 ====================
function s.reptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then
		--条件直接写在 chk 里，避免部分时点连续效果的条件不被求值
		return s.hasmat(c) and not c:IsReason(REASON_REPLACE)
			and c:CheckRemoveOverlayCard(tp,1,REASON_DESTROY)
	end
	if Duel.SelectEffectYesNo(tp,c,96) then
		--把这张卡持有的1个超量素材取除（送去墓地）
		c:RemoveOverlayCard(tp,1,1,REASON_DESTROY)
		return true
	else
		return false
	end
end
