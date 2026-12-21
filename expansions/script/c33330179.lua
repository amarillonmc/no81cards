--c33330179 互乘起爆符
--给予对方200伤害，自己从卡组抽1张。那之后，对方可以让这个效果适用2次；
--此后双方交替选择：是否让这个效果适用「上次对方选择适用次数」的2倍次数，直到一方停止适用。
local s,id,o=GetID()

function s.initial_effect(c)
	--发动：这个卡名的卡1回合只能发动1张
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_DAMAGE+CATEGORY_DRAW)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.target)
	e1:SetOperation(s.operation)
	c:RegisterEffect(e1)
end

function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,200)
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end

function s.operation(e,tp,eg,ep,ev,re,r,rp)
	--公共参数
	local t1=2		--该效果剩余的适用次数
	local p1=tp		--适用该效果的玩家
	local p2=1-tp	--受到伤害的玩家
	local flag1=true	--循环结束标志
	--适用基础效果：p2受到200伤害，p1从卡组抽1张
	Duel.Damage(p2,200,REASON_EFFECT)
	if Duel.GetLP(p1)<=0 or Duel.GetLP(p2)<=0 then
		flag1=false
	else
		Duel.Draw(p1,1,REASON_EFFECT)
	end
	--将p1与p2互换：此后由对方来决定是否让这个效果继续适用
	p1,p2=p2,p1
	--外层while循环：决定该效果的适用玩家
	while t1>0 and flag1 do
		--t2＝此次的剩余适用数值，t3＝此次的最大适用数值
		local t2=t1
		local t3=t1
		--本轮新增的适用次数只由本轮的选择累加
		t1=0
		--内层while循环：该玩家每次选择效果的适用方式
		while t2>0 and flag1 do
			--弹窗给p1信息：已经适用过(t3-t2)次效果，接下来还有(t2)次可以适用
			--注：SelectOption的提示只能引用CDB静态strings，无法格式化动态数值，
			--     故提示语使用aux.Stringid(id,0)的通用文本，次数以t3-t2与t2为准
			Duel.Hint(HINT_SELECTMSG,p1,aux.Stringid(id,0))
			--选项1「全部适用」/选项2「适用2次」/选项3「停止适用」
			local op=Duel.SelectOption(p1,aux.Stringid(id,1),aux.Stringid(id,2),aux.Stringid(id,3))
			if op==0 then
				--「全部适用」：p1抽t2张卡，p2受到t2×200伤害
				Duel.Damage(p2,t2*200,REASON_EFFECT)
				Duel.Draw(p1,t2,REASON_EFFECT)
				t1=t1+t2*2
				t2=0
			elseif op==1 then
				--「适用2次」：p1抽2张卡，p2受到400伤害
				Duel.Damage(p2,400,REASON_EFFECT)
				Duel.Draw(p1,2,REASON_EFFECT)
				t2=t2-2
				t1=t1+4
			else
				--「停止适用」
				t2=0
			end
			--一方LP归0则结束整个循环
			if Duel.GetLP(p1)<=0 or Duel.GetLP(p2)<=0 then flag1=false end
		end
		--内层循环结束，将p1与p2互换
		p1,p2=p2,p1
	end
end
