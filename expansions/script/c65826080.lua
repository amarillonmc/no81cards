--蓝色肥鱼的引雷针
--①：在自己场上把1只「电球衍生物」特殊召唤或当作永续魔法卡表侧表示放置。
--  那之后，接下来双方合计2个回合的准备阶段各再进行1次这个处理（强制、不开连锁、不取对象，无空位跳过）。
--②：这张卡在墓地存在的场合，自己把「蓝色肥鱼」卡的效果发动时才能发动。
--  把墓地的这张卡除外，那个效果发动时对方不能对应那个效果的发动把卡的效果发动
--  （即时询问、不开新连锁；同一效果最多1次；自己再连锁后限制解除；无1回合1次）。
local s,id,o=GetID()
local TOKEN=65826000
local SETCODE=43570
function s.initial_effect(c)
	aux.AddCodeList(c,TOKEN)
	--① 发动：放置1只电球衍生物，并登记接下来的2个准备阶段再处理
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_SSET)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
	--② 墓地：自己把「蓝色肥鱼」卡的效果发动时即时询问（EVENT_CHAINING 的连续效果，不开连锁）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EVENT_CHAINING)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e2:SetCondition(s.lncon)
	e2:SetOperation(s.lnop)
	c:RegisterEffect(e2)
end
--自己空着的主要怪兽区数量、魔法与陷阱区域数量
function s.zonecount(tp)
	return Duel.GetLocationCount(tp,LOCATION_MZONE,tp,LOCATION_REASON_TOFIELD),
		Duel.GetLocationCount(tp,LOCATION_SZONE,tp,LOCATION_REASON_TOFIELD)
end
--禁止掩码：自己场上已经有卡的区域 + EX区(bit5/6) + 场地(bit13)，SelectField 里这些都不可选
function s.forbidmask(tp,location)
	local forbid=location==LOCATION_MZONE and 0x3fe0 or 0x201f
	for tc in aux.Next(Duel.GetMatchingGroup(nil,tp,location,0,nil)) do
		local seq=tc:GetSequence()
		if location==LOCATION_MZONE then
			forbid=forbid|(1<<seq)
		else
			forbid=forbid|(1<<(8+seq))
		end
	end
	return forbid
end
function s.cansp(tp,mz)
	return mz>0 and Duel.IsPlayerCanSpecialSummonMonster(tp,TOKEN,SETCODE,0x4021,2000,0,1,RACE_THUNDER,ATTRIBUTE_EARTH,POS_FACEUP)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		local mz,sz=s.zonecount(tp)
		return s.cansp(tp,mz) or sz>0
	end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,0)
end
--放置1只「电球衍生物」：可特召就二选一，只有一种可行时自动选；无空位/不能特召则不处理
function s.place_token(tp)
	local mz,sz=s.zonecount(tp)
	if not s.cansp(tp,mz) then mz=0 end
	if mz==0 and sz==0 then return end
	local mode
	if mz>0 and sz>0 then
		mode=Duel.SelectOption(tp,aux.Stringid(id,3),aux.Stringid(id,4))
	elseif mz>0 then
		mode=0
	else
		mode=1
	end
	local zone=0
	if mode==0 then
		zone=Duel.SelectField(tp,1,LOCATION_MZONE,0,s.forbidmask(tp,LOCATION_MZONE),TOKEN)
	else
		zone=Duel.SelectField(tp,1,LOCATION_SZONE,0,s.forbidmask(tp,LOCATION_SZONE),TOKEN)
	end
	if zone==0 then return end
	local token=Duel.CreateToken(tp,TOKEN)
	if not token then return end
	if zone&0x7f~=0 then
		local seq=0
		for i=0,4 do
			if (zone>>i)&1==1 then seq=i break end
		end
		Duel.SpecialSummonStep(token,0,tp,tp,false,false,POS_FACEUP,0x1<<seq)
		Duel.SpecialSummonComplete()
	else
		local seq=0
		for i=0,4 do
			if (zone>>(8+i))&1==1 then seq=i break end
		end
		--魔陷区放置的场合当作永续魔法卡表侧表示（官方写法：MoveToField 后挂 EFFECT_CHANGE_TYPE）
		if Duel.MoveToField(token,tp,tp,LOCATION_SZONE,POS_FACEUP,true,0x1<<seq) then
			local et=Effect.CreateEffect(token)
			et:SetCode(EFFECT_CHANGE_TYPE)
			et:SetType(EFFECT_TYPE_SINGLE)
			et:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
			et:SetReset(RESET_EVENT+RESETS_STANDARD-RESET_TURN_SET)
			et:SetValue(TYPE_SPELL+TYPE_CONTINUOUS)
			token:RegisterEffect(et)
		end
	end
end
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	--先处理1次
	s.place_token(tp)
	--再登记：接下来双方合计2个回合的准备阶段各强制再处理1次
	--用 EVENT_PHASE_START+PHASE_STANDBY（即时事件，不开连锁）；若用 EVENT_PHASE+PHASE_STANDBY 会进入连锁窗口
	local e2=Effect.GlobalEffect()
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EVENT_PHASE_START+PHASE_STANDBY)
	e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e2:SetOperation(s.stbyop)
	--每经过1个准备阶段结束 RESET_PHASE 消耗1次；若发动时已经处于准备阶段，本阶段末会额外消耗1次，故+1
	local cnt=2
	if Duel.GetCurrentPhase()==PHASE_STANDBY then cnt=3 end
	e2:SetReset(RESET_PHASE+PHASE_STANDBY,cnt)
	Duel.RegisterEffect(e2,tp)
end
--准备阶段开始时强制处理：无空位跳过；不取对象；两种都可行时自己二选一
function s.stbyop(e,tp,eg,ep,ev,re,r,rp)
	local mz,sz=s.zonecount(tp)
	if not s.cansp(tp,mz) then mz=0 end
	if mz==0 and sz==0 then return end
	Duel.Hint(HINT_CARD,0,id)
	s.place_token(tp)
end
--② 条件：自己的「蓝色肥鱼」卡的效果发动时（只限自己发动的）
function s.lncon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsLocation(LOCATION_GRAVE) and c:IsAbleToRemove()
		and rp==tp and re and re:GetHandler() and re:GetHandler():IsSetCard(0xaa32)
end
--② 处理：同一个发动效果最多询问/使用1次；同意则除外自身并限制对方对应那个效果的发动
function s.lnop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	_G.BLUEFISH_LIGHTNING_USED=_G.BLUEFISH_LIGHTNING_USED or {}
	local cid=Duel.GetChainInfo(ev,CHAININFO_CHAIN_ID)
	if not cid or _G.BLUEFISH_LIGHTNING_USED[cid] then return end
	if not Duel.SelectYesNo(tp,aux.Stringid(id,1)) then return end
	if not c:IsLocation(LOCATION_GRAVE) or not c:IsAbleToRemove() then return end
	Duel.Hint(HINT_CARD,0,id)
	if Duel.Remove(c,POS_FACEUP,REASON_EFFECT)==0 then return end
	_G.BLUEFISH_LIGHTNING_USED[cid]=true
	--限制：那个效果发动者(orig)的对方不能对应那个发动把卡效果发动
	--core.chain_limit 在新连锁环节加入时与连锁结束时清空 → 自己再连锁后对方可以继续跟
	local orig=rp
	local n0=Duel.GetCurrentChain()
	Duel.SetChainLimit(function(e2,lp,act)
		return not (act==1-orig and Duel.GetCurrentChain()==n0)
	end)
end
