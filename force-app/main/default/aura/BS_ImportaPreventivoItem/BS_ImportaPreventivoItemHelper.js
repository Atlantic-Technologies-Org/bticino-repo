({
    countRighePrev : function(component, event, helper) {
        var helper = this;
        var action = component.get('c.countRighe');
        var importPrevId = component.get('v.prev2ImportId');
        console.log('MIRKO::importPrevId::'+importPrevId);
        action.setParams({importPrevId:importPrevId});
        action.setCallback(this, function (result) {
            var state = result.getState();
            console.log("##MIRKO::bCountRighe1::"+component.get("v.bCountRighe"));
            if (state === "SUCCESS") {
                component.set("v.bCountRighe", result.getReturnValue());
                var bCount = component.get("v.bCountRighe");
                console.log('##MIRKO::bCount::'+bCount);
                if(!bCount){
                    component.set("v.messaggioWarning", "Dopo aver cliccato \'Importa\', attendere la chiusura automatica della finestra");
                }
                else{
                    component.set("v.messaggioWarning", "Le righe di preventivo da copiare sono molte ed il processo avverrà in modalità batch");
                }
                var messaggioWarning = component.get("v.messaggioWarning");
                console.log('##MIRKO::messaggioWarning::'+messaggioWarning);
            }
            else if (state === "INCOMPLETE") {
                console.log("Operation Incomplete");
            }
			else if (state === "ERROR") {
                var errors = result.getError();
                console.log("Error Count::"+JSON.stringify(errors));
            }
        });
        $A.enqueueAction(action); 
    }
})