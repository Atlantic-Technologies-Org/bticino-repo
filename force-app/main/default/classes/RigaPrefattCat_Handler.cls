/**
*           Autore:     Andrea Borsani
*   Data creazione:     20/12/2011
*         Modifica:
*      Descrizione:     Gestisce le operazioni sulle righe prefatturazione CAT  
**/
global class RigaPrefattCat_Handler {

     static webservice String DeleteSelectedRows(List<Id> listSelectedRows){
        
        String retVal='';
        
        try{
            
            List<Z_RigheFatturaCAT__c> listPreFattCat = [select id 
                                                         from Z_RigheFatturaCAT__c
                                                         where id in :listSelectedRows ] ;
            
            if(!listSelectedRows.isEmpty())
                delete listPreFattCat;
                
        }catch(Exception e){
            retVal = ''+e;
        }

        return retVal;
     }

    
}