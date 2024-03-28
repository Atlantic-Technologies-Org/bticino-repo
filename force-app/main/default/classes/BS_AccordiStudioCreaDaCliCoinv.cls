/**
*
*   Data creazione: 14/01/2019
*   Descrizione:    Da componente lightning Genera un Accordo Studio partendo dal
*                   Clienti Coinvolti, presente sul Lavoro
*
*   Modifica:
*
**/
public class BS_AccordiStudioCreaDaCliCoinv {
    public Z_Clienti_Coinvolti__c   clienteCC   {get;set;}
    public Z_Accordo_Studio__c      accStudio   {get;set;}
    public boolean isError {get;set;}
    public boolean noItem {get;set;}
    public string msgErr, msgErr0, msgErr1;
    String idLv ;


    public BS_AccordiStudioCreaDaCliCoinv(){
    }

    public boolean CheckAccS (String aSt) {
        boolean aSok = false;
        if (aSt == null){return aSok;}
        List<String> aSselec = aSt.split(';');
        for(String AcS : aSselec ) {
            if ( AcS =='ACCORDO STUDIO TECNICO') {
                aSok = true;
            }
        }
        return aSok ;
    }

    public void setPercStd ( Z_Accordo_Studio__c aSt, Z_Clienti_Coinvolti__c cCaS ) {
        if (cCaS.Z_Progetto__r.PotenzialeBticino_SUM__c <= 100000) {ast.Z_Percentuale_std__c = '5';}
        if (cCaS.Z_Progetto__r.PotenzialeBticino_SUM__c > 100000 && cCaS.Z_Progetto__r.PotenzialeBticino_SUM__c <= 200000) {ast.Z_Percentuale_std__c = '4';}
        if (cCaS.Z_Progetto__r.PotenzialeBticino_SUM__c > 200000 && cCaS.Z_Progetto__r.PotenzialeBticino_SUM__c <= 300000) {ast.Z_Percentuale_std__c = '3';}
        if (cCaS.Z_Progetto__r.PotenzialeBticino_SUM__c > 300000 ) {ast.Z_Percentuale_std__c = '2';}
    }




    public Map<Z_Accordo_Studio__c,String> BS_AccordiStudio_CreaDaCliCoinv(Id idCc, Id idLv){
        Map<Z_Accordo_Studio__c,String> returnAccordoError = new Map<Z_Accordo_Studio__c,String>();

        Z_Accordo_Studio__c accStudio = new Z_Accordo_Studio__c();
        isError = false;
        noItem = false;
        msgErr = '';


        if(idCc!=null && idLv!=null) {

            // Controllo se Progetto ha un AS attivo
            List<Z_Accordo_Studio__c> lAccStudio = [SELECT id, Name ,Z_Progetto__r.Name FROM Z_Accordo_Studio__c WHERE Z_Progetto__c =: idLv AND Z_AS_InCorsoValidita__c = true ];

            if(lAccStudio.isEmpty()){
            // Carico il cliente Coinvolto
                List<Z_Clienti_Coinvolti__c> vClienteCoinv = [SELECT id, Name,Z_Account__c,Z_Progetto__c,Z_Progetto__r.Z_Mercato__c,Z_Progetto__r.Z_Settore_di_Mercato__c,Z_Progetto__r.Z_Indirizzo__c,
                                                                Z_Progetto__r.Z_Citta__c,Z_Progetto__r.Z_CAP__c,Z_Progetto__r.Z_Provincia__c,Z_Progetto__r.Z_Nazione__c,
                                                                Z_Progetto__r.PotenzialeBticino_SUM__c,Z_Progetto__r.AnnoUltimoOrdine__c,Z_Progetto__r.TrimestreUltimoOrdine__c, Z_Progetto__r.Z_Accordo_S_Tecnico__c
                                                                FROM Z_Clienti_Coinvolti__c WHERE id=: idCc];


                if(!vClienteCoinv.isEmpty()) {
                    clienteCC = vClienteCoinv[0];

                    if (!CheckAccS (clienteCC.Z_Progetto__r.Z_Accordo_S_Tecnico__c)) {
                        isError = true;
                        msgErr  += 'Attributo Accordo Studio non definito sul progetto.';
                    }


                    // Verifico che il Valore del Totale Potenziale FTC inserito su Dati economici > 0
                    if (clienteCC.Z_Progetto__r.PotenzialeBticino_SUM__c <= 0) {
                        isError = true;
                        msgErr  += ' Totale Potenziale FTC (somma dei dati economici) = 0 ';
                    }

                    // Controllo la Data di Prevista Chiusura
                    Integer aPrevC = clienteCC.Z_Progetto__r.AnnoUltimoOrdine__c!=null?Integer.ValueOf(clienteCC.Z_Progetto__r.AnnoUltimoOrdine__c):0;
                    //integer aPrevC = integer.valueof(clienteCC.Z_Progetto__r.AnnoUltimoOrdine__c);
                    integer annoCo = Date.today().Year();
                    if (aPrevC < annoCo) {
                        isError = true;
                        msgErr  += ' - Anno Trimestre Previsto ultimo Ordine antecendete anno attuale o non compilato';
                    }

                    if (!isError) {
                        clienteCC = vClienteCoinv[0];
                        // Creao l'accordo
                        accStudio.Z_Studio__c       = clienteCC.Z_Account__c;
                        accStudio.Z_Data_Accordo__c = date.today();
                        accStudio.Z_Progetto__c     = clienteCC.Z_Progetto__c;
                        accStudio.Z_Stato__c        = 'Bozza';
                        accStudio.Z_Corr_Max_Er__c  = 0;
                        // Imposto la percentuale in base al Potenziale Gruppo
                        setPercStd ( accStudio, clienteCC );
                    }
                    else{
                        isError = true;
                        msgErr = 'Non é possibile creare accordo per la mancanza delle seguenti informazioni: ' + msgErr;
                        //systemMessage.messageWarning('Non é possibile creare accordo per la mancanza delle segue;nti informazioni: ' + msgErr );
                    }
                } //if(!vClienteCoinv.isEmpty())
            } 
            else{
                isError = true;
                msgErr = 'Accordo Studio già presente per il lavoro: ' + lAccStudio[0].Z_Progetto__r.Name;
                //systemMessage.messageWarning('Accordo Studio già presente per il lavoro: ' + lAccStudio[0].Z_Progetto__r.Name);
            } //if(lAccStudio.isEmpty())
        } //if(idCc!=null && idLv!=null)

        returnAccordoError.put(accStudio,msgErr);

        return returnAccordoError;
    }
}