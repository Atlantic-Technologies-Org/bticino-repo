// Selezione Modello UPS nei Contratti
public class SelezioneModelloUPS {
    
    String                          serNum;
    String                          modUPSCode {get; set;}
    public List<Z_Modello_UPS__c>   modUPS {get; set;}    

    public SelezioneModelloUPS () {

        serNum = ApexPages.currentPage().getParameters().get('serNum');
        
        // Recupero i Modelli UPS
        getModUPS();

    }

    public List<Z_Modello_UPS__c> getModUPS() { 
        try { 
            if(modUPS==null) {
            
                // Recupero il Codice del Modello UPS dal Serial Number
                //String serNum = [Select Z_Serial_Number_UM__c From Contract Where Id = :contrCode].Z_Serial_Number_UM__c;
                modUPSCode = serNum.subString(3,5);
            
                // REcupero i Modelli UPS che corrispondono al Codice nel Serial Number
                modUPS = [Select Z_Prodotto_BT__c, Z_Etichetta__c, Z_Descrizione_Modello_UPS__c, Z_Codice_Modello_UPS__c, Name, Id 
                          From Z_Modello_UPS__c 
                          Where Z_Codice_Modello_UPS__c = :modUPSCode
                          Order by Name];
                return modUPS;
            }
        } catch(Exception e) {
            SystemMessage.controllerError('SelezioneModelloUPS', e);
            return null;
        }
        return null;
    }

}