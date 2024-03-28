/**
 * Created by ftrapani on 09/01/2020.
 */

public class CodiceMasterTrattativeHandler {
    public static void verificaAltriInsert(List<Z_Codici_Master_Trattative__c> codiciMasterTrattativeNew){


        String myUSerId = UserInfo.getUserId();
        //system.debug('triggerbdebug myUSerId ' + myUSerId);
        List<Z_Codici_Master_Trattative__c> alreadyInList = [SELECT Trattativa__c, Z_Codice_Master__c, Z_Importo__c, Z_Peso__c FROM Z_Codici_Master_Trattative__c WHERE CreatedDate > :Datetime.now().addSeconds(-6) AND CreatedById = :myUSerId];

        for(Z_Codici_Master_Trattative__c cmt : codiciMasterTrattativeNew){
            for(Z_Codici_Master_Trattative__c alreadyInDB : alreadyInList){
                system.debug(cmt.Trattativa__c + ' ' + alreadyInDB.Trattativa__c);
                if(cmt.Trattativa__c==alreadyInDB.Trattativa__c){

                    cmt.addError('E\' già in corso un processo di erogazione materiale omaggio su questa trattativa. Riprova tra qualche secondo');
                }
            }
        }


    }
}