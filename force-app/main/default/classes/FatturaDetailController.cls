/**
*
* Autore:       Carmine Barbuto
* Data:         09/09/2011
* Descrizione:  Classe per gestire la clonazione custom dei moduli. Vengono copiati solo
*               alcuni campi.
*
**/
public class FatturaDetailController {
    
    public Z_FatturaMensileCAT__c       fattura     {get; set;}
    public List<Z_RigheFatturaCAT__c>   righe       {get; set;}
    
    public FatturaDetailController()
    {
        String fatID    = Apexpages.currentPage().getParameters().get('fatId');
        //20/01/2012 Lcoccia aggiunti campi per gestione differenziata importi
        fattura         = [SELECT Id, Name, Z_CAT__c, Z_Periodo__c, Z_ModuliNum__c, Z_Stato__c ,
                                  Z_ImportoTotale__c, Z_Spesa__c, Z_Mod_Amministrativi__c, Z_Importo_Inter_Spese__c
                           FROM Z_FatturaMensileCAT__c 
                           WHERE Id =: fatID];
                    
        //23/12/2011:ABorsani: aggiunto campo Z_ModuloIntervento__r.Name
        //20/01/2012 Lcoccia aggiunti campi per gestione differenziata importi        
        righe           = [SELECT Id, Name,Z_Spesa__c,Z_Stato__c,Z_SF_Selected__c,Z_Note__c,
                                  Z_NumeroIntervento__c,Z_Data_Intervento__c,Z_FatturaMensileCAT__c,
                                  Z_ImportoIntervento__c,Z_ModuloIntervento__c, Z_ModuloIntervento__r.Name ,
                                  Z_Importo_ModAmm__c, Z_Importo_Tot__c, Z_TotaleInterventi__c, Z_Spese_Int__c
                           FROM Z_RigheFatturaCAT__c 
                           WHERE Z_FatturaMensileCAT__c =: fatID];
    }
}