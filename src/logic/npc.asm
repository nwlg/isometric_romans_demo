

; ix - ACTOR ptr
InitNpc_1:
        ;ld		[ix+ACTOR.SpriteId], SCENE_GUY_RIGHT_1
        ret



; ix - ACTOR ptr
LogicNpc_1:

        ret



Npc1UpdateScene:
        ld       b,15
        jp       Anim2FramesActor
        ;jr.     Enemy1UpdateScene
