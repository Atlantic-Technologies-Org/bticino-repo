({
    /*
    navigateToURL00 : function(component, event, helper) {
        var urlEvent = $A.get("e.force:navigateToURL");
        urlEvent.setParams({"url": 'https://www.google.com'});
        urlEvent.fire();
    },
    navigateToURL01 : function(component, event, helper) {
        var urlEvent = $A.get("e.force:navigateToURL");
        urlEvent.setParams({"url": 'https://www.google.it/maps'});
        urlEvent.fire();
    },
	*/    
    navigateToURL02 : function(component, event, helper) {
        var urlEvent = $A.get("e.force:navigateToURL");
        urlEvent.setParams({"url": '/apex/SearchFirst '});
        urlEvent.fire();
    },
	/*    
    navigateToURL03 : function(component, event, helper) {
        var urlEvent = $A.get("e.force:navigateToURL");
        urlEvent.setParams({"url": 'https://www.niiprogetti.it/'});
        urlEvent.fire();
    },
    */
    navigateToURL04 : function(component, event, helper) {
        var urlEvent = $A.get("e.force:navigateToURL");
        urlEvent.setParams({"url": '/apex/AccountApprovalReport'});
        urlEvent.fire();
    },
    navigateToURL05 : function(component, event, helper) {
        var urlEvent = $A.get("e.force:navigateToURL");
        urlEvent.setParams({"url": '/apex/ProgettiCoinvoltoReport'});
        urlEvent.fire();
    },
    navigateToURL06 : function(component, event, helper) {
        var urlEvent = $A.get("e.force:navigateToURL");
        urlEvent.setParams({"url": '/apex/AggiornaCostoKM'});
        urlEvent.fire();
    },
    navigateToURL07 : function(component, event, helper) {
        var urlEvent = $A.get("e.force:navigateToURL");
        urlEvent.setParams({"url": '/apex/ContrattiInScadenzaReport'});
        urlEvent.fire();
    },
    navigateToURL08 : function(component, event, helper) {
        var urlEvent = $A.get("e.force:navigateToURL");
        urlEvent.setParams({"url": '/apex/ContrattiManutenzioneReport'});
        urlEvent.fire();
    }/*,
    navigateToURL09 : function(component, event, helper) {
        var urlEvent = $A.get("e.force:navigateToURL");
        urlEvent.setParams({"url": 'http://btleg.it.dialeg.com/bticino/intranet/index.jhtml'});
        urlEvent.fire();
    },
    navigateToURL10 : function(component, event, helper) {
        var urlEvent = $A.get("e.force:navigateToURL");
        urlEvent.setParams({"url": 'http://bticinosulcampo.it.dialeg.com/ftc/tiki-index.php'});
        urlEvent.fire();
    }
    */
})