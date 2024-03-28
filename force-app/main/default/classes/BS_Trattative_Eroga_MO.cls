/**
*	Autore: 			MRigamonti
*	Data creazione: 	25/03/2019
*	Descrizione:		Porting Lightning Eroga_MO
**/
global with sharing class BS_Trattative_Eroga_MO
{
    @AuraEnabled
	global static String erogaMO(String idTrattativa)
	{
        String sResult;
        try
        {
            List<Trattativa__c> lstTrattative = [SELECT Id, Modalita_Recupero__c, Da_cumulare__c, DirettaSuCF__c, Cliente__r.Z_Stato_Fatt__c, /*TrattativaOneShot__c, BICSWITCHON, flag non più utile*/ Tipo_Trattativa__c, Erogazione_Terminata__c FROM Trattativa__c WHERE Id =:idTrattativa LIMIT 1];

            Id idUtente = UserInfo.getUserId();
            //List<User> lstUser = new List<User>();
            List<User> lstUser = [SELECT Z_Disable_Erog_MO__c, ProfileId, Profile.Name, Name FROM User WHERE Id =:idUtente LIMIT 1];
            if(lstTrattative.size() != 1){
                sResult = ControlloAbilitazioneProfili.errMsgNoTratt;
            }
            else if(lstUser.size() != 1){
                sResult = ControlloAbilitazioneProfili.errMsgNoUser;
            }
            else{
                Trattativa__c trattativaSel = lstTrattative[0];
                User activeUser = lstUser[0];
                if(trattativaSel.Erogazione_Terminata__c) {
                    sResult = System.Label.ErroreFlagErogazioneTerminataTrue;
                }
                else if(trattativaSel.Modalita_Recupero__c == 'MR01'){
                    sResult = ControlloAbilitazioneProfili.checkProfile(idTrattativa);
                    if(sResult!=''){
                        return sResult;
                    }
                    /*
                    BICSWITCHON: modificato controllo per le trattative oneshot, adesso si verifica il tipo trattativa Tipo_Trattativa__c== Cost.NEGOZIAZIONE_01
                    else if(trattativaSel.TrattativaOneShot__c){


                    else if(trattativaSel.Tipo_Trattativa__c== Cost.NEGOZIAZIONE_01){
                        sResult = CodiceMaster_Mod3.erogaMO_OneShot(idTrattativa);
                    }
                    */
                    else{
                        /*if((trattativaSel.Tipo_Trattativa__c == Cost.NEGOZIAZIONE_06 || trattativaSel.Tipo_Trattativa__c == Cost.NEGOZIAZIONE_01) && ( BICSWITCHON activeUser.Z_Disable_Erog_MO__c || !trattativaSel.Da_cumulare__c) BICSWITCHON ){*/
                        if(activeUser.Z_Disable_Erog_MO__c){//BICSWITCHON
                            sResult = Label.UtenteNonAbilitatoMO;//'Errore: L\'utente non è abilitato all\'erogazione del Materiale Omaggio per questa tipologia di trattativa.'; BICSWITCHON
                        } else if(!trattativaSel.Da_cumulare__c){//BICSWITCHON
                            sResult = Label.ErroreFlagDaCumulareMO;
                        } else{
                            //BICSIWTCHON
                            if(trattativaSel.Tipo_Trattativa__c == '01' && trattativaSel.DirettaSuCF__c == true){
                                sResult = Label.ErogazioneOneShotClienteFinale;//'Per le trattative One Shot su cliente finale effettuare l\'erogazione tramite "Eroga Articoli"'; BICSWITCHON
                            } else {
 
                                PageReference selTrattativa = Page.cmSelTrattativa;
                                sResult = 'URL:' + selTrattativa.getUrl();
                            }
                        }
                    }
                }
                else{
                    sResult = Label.ImpossibileErogareMOsuDiversoMO;//'Errore: Non è possibile erogare del materiale omaggio su una trattativa con modalità di recupero diversa da Materiale Omaggio.'; BICSWITCHON
                }
            } 
        }
        catch (Exception e){System.debug(e);sResult = 'Errore: '+ e.getMessage();}
        return sResult;
    }
}