/**
 * Created by mmarinelli on 10/12/2020.
 */

public class AltroClienteCoinvoltoHandler {
    public void populateKey(List<Z_Altri_Clienti_Coinvolti_Impianto__c> triggerNew,Map<Id,Z_Altri_Clienti_Coinvolti_Impianto__c> mapOld) {
        for (Z_Altri_Clienti_Coinvolti_Impianto__c myCliente : triggerNew) {
            if(mapOld == null ||(mapOld!=null && (myCliente.Z_Impianto__c!=mapOld.get(myCliente.Id).Z_Impianto__c || myCliente.Z_Cliente__c!=mapOld.get(myCliente.Id).Z_Cliente__c))){
                Id var18IdImp = myCliente.Z_Impianto__c;
                String var18StrImp = '';
                Id var18IdCli = myCliente.Z_Cliente__c;
                String var18StrCli = '';
                if(String.isNotBlank(myCliente.Z_Impianto__c)){
                    var18IdImp = myCliente.Z_Impianto__c;
                    var18StrImp = ''+var18IdImp;

                }
                if(String.isNotBlank(myCliente.Z_Cliente__c)){
                    var18IdCli = myCliente.Z_Cliente__c;
                    var18StrCli = ''+var18IdCli;
                }
                myCliente.AssetIdTec__c = var18StrImp;
                myCliente.ClienteIdTec__c = var18StrCli;
            }

        }
    }
}