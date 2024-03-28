/**
*   Autore:         Andrea Borsani
*   Data creazione: 17/03/2015
*   Descrizione:    Contiene metodi per i calcoli sulle righe mdn
*
**/
public class Util_RigheMDN {

    //17/03/2015:ABorsani: utilizzato per calcoli su extrasconto cumulate
    public static decimal calcolaSconto(Z_Righe_MDN__c riga){
        
        system.debug('$$$ riga.Z_RecCumStim__c '+riga.Z_RecCumStim__c+ ' - riga.Z_Fatt_Target_Famiglia__c '+riga.Z_Fatt_Target_Famiglia__c+ 
                    ' - riga.Z_Sconto__c '+riga.Z_Sconto__c+ '- riga.Z_Sconto_Base__c '+riga.Z_Sconto_Base__c+
                    ' - riga.Z_Scost_Listini__c '+riga.Z_Scost_Listini__c+ ' - riga.Z_Sconto_GG__c '+riga.Z_Sconto_GG__c);
                    
        integer scaleScontoFinale   =   Z_Righe_MDN__c.Z_Sconto__c.getDescribe().getScale();
        
        //Il numeratore non deve essere intero altrimenti risultati della divisione diventano interi
        decimal numeratore      = 1;
        decimal scontoFinale = (1- ( numeratore/ (
                                            (riga.Z_RecCumStim__c/ (riga.Z_Fatt_Target_Famiglia__c * (1- riga.Z_Scost_Listini__c/100)* (1- riga.Z_Sconto_GG__c/100)))+
                                            (numeratore/(1-riga.Z_Sconto_Base__c/100))
                                        )
                                       )
                                    )*100;
        
        system.debug('$$$ scontoFinale before arr '+scontoFinale);
        scontoFinale = Util_Decimal.arrotondaValore(scontoFinale, scaleScontoFinale, true);
        system.debug('$$$ scontoFinale '+scontoFinale);
        return scontoFinale;
    }
    
    //17/03/2015:ABorsani: utilizzato per calcoli su extrasconto cumulate
    public static decimal calcolaFatturato(Z_Righe_MDN__c riga){
        
        system.debug('$$$ riga.Z_RecCumStim__c '+riga.Z_RecCumStim__c+ ' - riga.Z_Fatt_Target_Famiglia__c '+riga.Z_Fatt_Target_Famiglia__c+ 
                    ' - riga.Z_Sconto__c '+riga.Z_Sconto__c+ '- riga.Z_Sconto_Base__c '+riga.Z_Sconto_Base__c+
                    ' - riga.Z_Scost_Listini__c '+riga.Z_Scost_Listini__c+ ' - riga.Z_Sconto_GG__c '+riga.Z_Sconto_GG__c);
        
        //Il numeratore non deve essere intero altrimenti risultati della divisione diventano interi
        decimal fatturato =  riga.Z_RecCumStim__c * ((1- riga.Z_Sconto__c/100) * (1- riga.Z_Sconto_Base__c/100))/ 
                            ((1- riga.Z_Scost_Listini__c/100)* (1-riga.Z_Sconto_GG__c/100)* ((riga.Z_Sconto__c - riga.Z_Sconto_Base__c )/100) );
        
        integer scaleFatturato  =   Z_Righe_MDN__c.Z_Fatt_Target_Famiglia__c.getDescribe().getScale();
        
        fatturato = Util_Decimal.arrotondaValore(fatturato, scaleFatturato, true);
        system.debug('$$$ fatturato '+fatturato);
        return fatturato;
    }
    
    //30/11/2015:ABorsani: utilizzato per univocità numero progressivo di linea all'interno della trattativa
    public static void IdRigaUnivoco(Z_Righe_MDN__c riga){
        
        riga.Z_IdRigaUnivoco__c = riga.Trattativa__c+'_'+riga.Z_Id_Riga__c;
    } 
    
}