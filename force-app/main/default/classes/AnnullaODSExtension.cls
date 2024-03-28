/**
 * Created by Gabriele Vitanza on 22/10/2020.
 * Classi di Test: AnnullaODSExtensionTest
 */

public with sharing class AnnullaODSExtension {
    String errore;
    public List<Id> odsId {get;set;}
    public AnnullaODSExtension(ApexPages.StandardSetController stdCtrlSet){
        Map<Id, SObject> odsMap = new Map<Id, SObject> (stdCtrlSet.getSelected());
        odsId = new List<Id> (odsMap.keySet());
    }
    public void callAnnullaODSMethod(){
        System.debug('ODS IDs -------> ' + odsId);
        if(odsId.size() >= 1) {
            errore = OrdServizio_Handler.annullaODS(odsId);
            if (String.isNotBlank(errore)) {
                ApexPages.Message myMsg = new ApexPages.Message(ApexPages.Severity.ERROR, errore);
                ApexPages.addMessage(myMsg);
            }else{
                ApexPages.Message myMsg = new ApexPages.Message(ApexPages.Severity.CONFIRM, 'Operazione avvenuta con successo!');
                ApexPages.addMessage(myMsg);
            }
        }else{
            ApexPages.Message myMsg = new ApexPages.Message(ApexPages.Severity.WARNING, 'Seleziona almeno un ODS');
            ApexPages.addMessage(myMsg);
        }
    }
}