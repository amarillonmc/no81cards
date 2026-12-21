--蓝色肥鱼的暴涨
--①：在本次决斗中，以下效果适用。这张卡发动后不去墓地，里侧表示除外。
--●自己场上可以同时存在的「电球衍生物」「冰球衍生物」「离子球衍生物」「暗黑球衍生物」「玻璃球衍生物」的数量-1，
--  自己场上的怪兽的攻击力·守备力上升2000。
local s,id,o=GetID()
function s.initial_effect(c)
	aux.AddCodeList(c,65826000,65826005,65826010,65826015,65826020)
	--① 卡的发动：决斗中适用的持续标记 + 自己怪兽攻守光环，发动后里侧除外
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetOperation(s.op)
	c:RegisterEffect(e1)
end
function s.op(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	--上限-1 标记（给衍生物脚本 capop 计数用；FIELD_ONLY，卡离场后仍在）
	local m=Effect.GlobalEffect()
	m:SetType(EFFECT_TYPE_FIELD)
	m:SetCode(id)
	m:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	m:SetTargetRange(1,0)
	Duel.RegisterEffect(m,tp)
	--自己场上表侧怪兽攻击力+2000（里侧不受影响、对方怪兽不受影响、多张叠加）
	local ua=Effect.GlobalEffect()
	ua:SetType(EFFECT_TYPE_FIELD)
	ua:SetCode(EFFECT_UPDATE_ATTACK)
	ua:SetTargetRange(LOCATION_MZONE,0)
	ua:SetValue(2000)
	Duel.RegisterEffect(ua,tp)
	local ud=ua:Clone()
	ud:SetCode(EFFECT_UPDATE_DEFENSE)
	Duel.RegisterEffect(ud,tp)
	if c:IsRelateToEffect(e) then
		Duel.Remove(c,POS_FACEDOWN,REASON_EFFECT)
	end
end
