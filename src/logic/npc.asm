

; ix - ACTOR ptr
InitNpc_1:
        ld		[ix+ACTOR.SpriteId], SCENE_ENEMY_0
        ret



; ix - ACTOR ptr
LogicNpc_1:

        ret



Npc1UpdateScene:
        jr.     Enemy1UpdateScene
