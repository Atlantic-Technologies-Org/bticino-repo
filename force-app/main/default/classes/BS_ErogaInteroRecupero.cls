/*
	Autore:			Rosa Pepe / R.DellAcqua / MRigamonti
	Data creazione:	24/10/2012 - Riadattata 18/03/2019 - 01/04/2019 Modifica
	Descrizione:	Questa classe gestisce l'erogazione del MO per le trattative One Shot
					Controlla in modo preliminare se l'utente è abilitato all'erogazione
	Modifiche:		Spostate le funzionalità generiche in ControlloAbilitazioneProfili perché riutilizzate in altre classi
*/
public class BS_ErogaInteroRecupero {

  @AuraEnabled
  public static String erogaInteroRecupero(Id idTrattativa){
  String retVal='';
  List<Trattativa__c> lstTrattative = [SELECT Id, Name, OwnerId,Tipo_Trattativa__c,Modalita_recupero__c, Cliente__r.Z_Stato_Fatt__c, Canale__c,Erogazione_Terminata__c, Da_cumulare__c FROM Trattativa__c WHERE Id =:idTrattativa LIMIT 1];


  if(lstTrattative.size() != 1){
    retVal = ControlloAbilitazioneProfili.errMsgNoTratt;
  }
  else{
    Trattativa__c trat = lstTrattative[0];
    if(trat.Erogazione_Terminata__c) {
      retVal = System.Label.ErroreFlagErogazioneTerminataTrue;
    }
    else if (trat.Modalita_recupero__c == 'MR01'){
      retVal = ControlloAbilitazioneProfili.checkProfile(idTrattativa);
      if(retVal!=''){
        return retVal;
      }
      else{

        //BICSWITCHON 25/08/2020 per 06 proseguo solo se da cumulare = false
        //retVal = CodiceMaster_Mod2b.erogazioneTotale(idTrattativa);

        //if(trat.Tipo_Trattativa__c!=Cost.NEGOZIAZIONE_06 || (trat.Tipo_Trattativa__c==Cost.NEGOZIAZIONE_06 && !trat.Da_cumulare__c)){
        if(!trat.Da_cumulare__c){
          retVal = CodiceMaster_Mod2b.erogazioneTotale(idTrattativa);
        } else {
          retVal = System.Label.errorSpotSelloutDaCumulare;
        }

        // Gestisco l'erogazione Totale - Se trattativa == 08
        /*if(trat.Tipo_Trattativa__c==Cost.NEGOZIAZIONE_08){
        retVal = 'Errore: Non è possibile richiedere erogazione del materiale omaggio per trattative SO. Diretta su CF';
        }
        else{
        retVal = CodiceMaster_Mod2b.erogazioneTotale(idTrattativa);
        }*/
      }
    }
    else{
      retVal = 'Errore: Non è possibile erogare del materiale omaggio su una trattativa con modalità di recupero diversa da Materiale Omaggio.';
    }
  }
  return retVal;
  }
}