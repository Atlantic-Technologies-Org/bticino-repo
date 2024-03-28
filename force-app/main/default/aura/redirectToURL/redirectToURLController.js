/**
 * Created by dgagliardi on 11/09/2020.
 */

({
    invoke : function(component, event, helper) {
       // Get the record ID attribute
       var url = component.get("v.url");
       window.location.href = url;
       // Get the Lightning event that opens a record in a new tab
       //var urlEvent = $A.get("e.force:navigateToURL");
       //Toast event
       /*var toastEvent = $A.get("e.force:showToast");
            toastEvent.setParams({
                title : 'Success',
                message: 'Record successfully created!',
                messageTemplate: 'Record {0} created! See it {1}!',
                duration:' 5000',
                key: 'info_alt',
                type: 'success',
                mode: 'pester'
            });
        toastEvent.fire(); */
       // Pass the url to the event
       /*urlEvent.setParams({
             "url": url
           });
       // Open the url
       urlEvent.fire(); */

       var utilityAPI = component.find("utilitybar");
       utilityAPI.minimizeUtility();
    }
})