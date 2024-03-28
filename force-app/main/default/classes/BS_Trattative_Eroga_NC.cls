/**
*	Autore: 			MRigamonti
*	Data creazione: 	29/03/2019
*	Descrizione:		Porting Lightning Eroga_MO
**/
global with sharing class BS_Trattative_Eroga_NC
{
    @AuraEnabled
	global static String erogaNC(String idTrattativa){
        System.debug('BS_Trattative_Eroga_MO::erogaMO start');
        String sResult;
        try{
            List<Trattativa__c> lstTrattative = [SELECT Id, Modalita_Recupero__c, Da_cumulare__c, /*TrattativaOneShot__c, BICSWITCHON, flag non più utile*/ Tipo_Trattativa__c, Erogazione_Terminata__c
                FROM Trattativa__c WHERE Id =:idTrattativa LIMIT 1];
            System.debug('erogaMO::lstTrattative: '+lstTrattative);

            if(lstTrattative.size() != 1){
                sResult = ControlloAbilitazioneProfili.errMsgNoTratt;
            }
            else{
                Trattativa__c trattativaSel = lstTrattative[0];
                if(trattativaSel.Erogazione_Terminata__c) {
                    sResult = System.Label.ErroreFlagErogazioneTerminataTrue;
                }
                else if(trattativaSel.Modalita_Recupero__c == 'MR02')//Nota di credito
                {
                    sResult = ControlloAbilitazioneProfili.checkProfile(idTrattativa);
                    //sResult = ''; //Test
                    if(sResult!='')
                        return sResult;
                    else{
                        if((trattativaSel.Tipo_Trattativa__c!=Cost.NEGOZIAZIONE_06 && trattativaSel.Tipo_Trattativa__c!=Cost.NEGOZIAZIONE_01) || ((trattativaSel.Tipo_Trattativa__c==Cost.NEGOZIAZIONE_06 || trattativaSel.Tipo_Trattativa__c==Cost.NEGOZIAZIONE_01) && trattativaSel.Da_cumulare__c)){ /* BICSWITCHON 27/07/2020*/
                            PageReference selTrattativa = Page.cumulaNotaCredito;
                            sResult = 'URL:'+selTrattativa.getUrl();// + '?idTrattativa='+idTrattativa;
                        } else {
                            sResult = System.Label.errorSpotSelloutNonDaCumulare;
                        }
                    }
                }
                else {
                    sResult = 'Errore: Non è possibile richiedere l\'erogazione di una Nota di credito per una trattativa con modalità di recupero diversa da Nota di credito.';
                }
            }
        }
        catch (Exception e){System.debug(e);sResult = 'Errore: '+ e.getMessage();}
        return sResult;
    }
}