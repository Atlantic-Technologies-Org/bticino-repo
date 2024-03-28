({
	verifyCheck : function(component, event, helper) {
        var destinazioneListWR = component.get("v.destinazioneListWR");
        var bControllo = false;
        for (var j = 0; j < destinazioneListWR.length; j++) {
            if((destinazioneListWR[j].bSelezionato)==true){
                bControllo = true;
            }
        }
        if(bControllo){
            component.set("v.noRecord","false");
        }
        else{
            component.set("v.noRecord","true");
        }
	}
})