

; ix - ACTOR ptr
InitNpc_1:
        ;ld		[ix+ACTOR.SpriteId], SCENE_ROMAN_QUEUER_0_RIGHT_1
        ret



; ix - ACTOR ptr
LogicNpc_1:

        ret



Npc1UpdateScene:
        ld       hl,SCENE_SCRIBE_DOWN_0*256+SCENE_SCRIBE_DOWN_3
        ld       b,15
        jp       AnimNFramesActor
        ;jr.     Enemy1UpdateScene
