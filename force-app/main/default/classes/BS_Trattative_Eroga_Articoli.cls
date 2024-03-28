/**
*	Autore: 			MRigamonti
*	Data creazione: 	02/04/2019
*	Descrizione:		Porting Lightning Eroga_Articoli
**/
global with sharing class BS_Trattative_Eroga_Articoli
{
    @AuraEnabled
    global static String erogaArticoli(String idTrattativa)
    {
        System.debug('BS_Trattative_Eroga_Articoli::erogaArticoli start idTrattativa:'+idTrattativa);
        String sResult;
        try
        {
            List<Trattativa__c> lstTrattative = [SELECT Id, Modalita_Recupero__c, DirettaSuCF__c, /*TrattativaOneShot__c, BICSWITCHON, flag non più utile*/ Tipo_Trattativa__c, Canale__c, Cliente__r.Z_Stato_Fatt__c, Erogazione_Terminata__c
            FROM Trattativa__c WHERE Id =:idTrattativa LIMIT 1];
            System.debug('erogaArticoli::lstTrattative: '+lstTrattative);

            if(lstTrattative.size() != 1)
            {
                sResult = ControlloAbilitazioneProfili.errMsgNoTratt;
            }
            else
            {
                Trattativa__c trattativaSel = lstTrattative[0];
                //19-12-2019: blocco l'erogazione materiale omaggio per Lista Recuperi
                //BICSWITCHON 24/07/2020
                if(trattativaSel.Erogazione_Terminata__c) {
                    sResult = System.Label.ErroreFlagErogazioneTerminataTrue;
                }
                else if(trattativaSel.Tipo_Trattativa__c == '06'  /*|| trattativaSel.Tipo_Trattativa__c == '07'*/){
                    sResult = 'Errore: Non è possibile erogare materiale omaggio su una trattativa di tipo "Spot di Sellout".';
                } else {
                    //Materiale Omaggio
                    if(trattativaSel.Modalita_Recupero__c == 'MR01') {
                        //BICSWITCHON se la trattativa è oneshot sellin non posso erogare materiale omaggio
                        if(/*trattativaSel.Tipo_Trattativa__c == '01' && BICSWITCHON*/trattativaSel.DirettaSuCF__c == false){
                            sResult = 'Errore: Non è possibile eseguire l\'Eroga Articoli su una trattativa se non è diretta su Cliente Finale';
                            /*sResult = 'Errore: Non è possibile erogare del materiale omaggio su una trattativa One Shot se non è diretta su Cliente Finale';
                        } else if(trattativaSel.Tipo_Trattativa__c == '01' && trattativaSel.Cliente__r.Z_Stato_Fatt__c){
                            sResult = 'Errore: Non è possibile erogare del materiale omaggio su una trattativa One Shot su GG.';BICSWITCHON*/
                        } else {
                            sResult = ControlloAbilitazioneProfili.checkProfile(idTrattativa);
                            //sResult = ''; //Test
                            if(sResult!=''){
                                return sResult;
                            } else {
                                PageReference cmSelMOArticoli = Page.cmSelMO_Articoli;
                                sResult = 'URL:' + cmSelMOArticoli.getUrl();
                                /*if(trattativaSel.Tipo_Trattativa__c == Cost.NEGOZIAZIONE_08)//Spot a recupero su cliente finale
                                {
                                    sResult = 'Errore: Non è possibile richiedere l\'erogazione del materiale omaggio in quanto il flag \'Ordine evaso dal GG\' non è attivo. Attivarlo e riprovare.';
                                }
                                else
                                {
                                    PageReference cmSelMOArticoli = Page.cmSelMO_Articoli;
                                    sResult = 'URL:' + cmSelMOArticoli.getUrl();
                                }*/
                            }
                        }
                    } else {
                        sResult = 'Errore: Non è possibile erogare del materiale omaggio su una trattativa con modalità di recupero diversa da Materiale Omaggio.';
                    }
                }



            }
        }
        catch (Exception e)
        {
            System.debug(e);
            sResult = 'Errore: '+ e.getMessage();
        }
        return sResult;
    }
}