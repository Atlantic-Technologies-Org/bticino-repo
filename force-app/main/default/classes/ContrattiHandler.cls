/**
*  Autore:			MVitamia
*  Data creazione: 	09/01/2018
*  Descrizione:		Classe di supporto del trigger Contratti
*
* Edit: EScudo 18/01/2019
**/ 
public class ContrattiHandler {
    
    public static void AggiornaCodiceContratto(List<Contract> lstNew, Map<Id, Contract> mapOld){
        Map<String, Contract> MapCodiciContratto = New Map<String, Contract>();
        
        if(!lstNew.isEmpty()){
            for(Contract rowContratto : lstNew){
                //Escudo, 18/01/2019: moved logi on update from status 'Bozza' to status 'Attivato'
                if(mapOld.get(rowContratto.Id) != null && rowContratto.status == Cost.CONTRACT_STATUS_ATTIVATO && mapOld.get(rowContratto.Id).status == Cost.CONTRACT_STATUS_BOZZA){
                	MapCodiciContratto.put(rowContratto.Name, rowContratto);
                }
            } 
        }
        
        List<Z_CodiciContratto__c> lstCodiciContratto = [SELECT Id, Z_Assegnato__c,Z_Contratto__r.Id, Z_Data_Assegnazione__c, Z_Codice__c,Z_CodiceCodif__c
                                                         FROM Z_CodiciContratto__c 
                                                         WHERE Z_Codice__c IN: MapCodiciContratto.keySet() OR Z_CodiceCodif__c IN: MapCodiciContratto.keySet()];
        
        
        
        if(!lstCodiciContratto.isEmpty()){
            for(Z_CodiciContratto__c rowCodiceContratto : lstCodiciContratto){
                rowCodiceContratto.Z_Assegnato__c = true;
                rowCodiceContratto.Z_Data_Assegnazione__c = Date.today();
                System.debug('RowCodiceContratto.Z_Codice__c ' + rowCodiceContratto.Z_Codice__c);
                if(MapCodiciContratto.get(rowCodiceContratto.Z_Codice__c) != null){
                    System.debug('MapCodiciContratto.get(RowCodiceContratto.Z_Codice__c) ' + MapCodiciContratto.get(rowCodiceContratto.Z_Codice__c));
                    System.debug('MapCodiciContratto.get(RowCodiceContratto.Z_Codice__c).Id ' + MapCodiciContratto.get(rowCodiceContratto.Z_Codice__c).Id);
                    rowCodiceContratto.Z_Contratto__c = MapCodiciContratto.get(rowCodiceContratto.Z_Codice__c).Id;
                }else if(MapCodiciContratto.get(rowCodiceContratto.Z_CodiceCodif__c) != null){
                    System.debug('MapCodiciContratto.get(RowCodiceContratto.Z_CodiceCodif__c) ' + MapCodiciContratto.get(rowCodiceContratto.Z_CodiceCodif__c));
                    System.debug('MapCodiciContratto.get(RowCodiceContratto.Z_CodiceCodif__c).Id ' + MapCodiciContratto.get(rowCodiceContratto.Z_CodiceCodif__c).Id);
                    rowCodiceContratto.Z_Contratto__c = MapCodiciContratto.get(rowCodiceContratto.Z_CodiceCodif__c).Id;
                }
            }
        }
        Update lstCodiciContratto;
    }
}