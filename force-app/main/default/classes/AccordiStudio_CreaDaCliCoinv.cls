/**
*   Autore:         Roberto Dell'Acqua
*   Data creazione: 11/09/2014
*   Descrizione:    Genera un Accordo Studio partendo dal
*                   Clienti Coinvolti, presente sul Lavoro
*	Classe di test: Test_AccordiStudio
*   Modifica:
*
**/
public class AccordiStudio_CreaDaCliCoinv {
    public Z_Clienti_Coinvolti__c   clienteCC   {get;set;}
    public Z_Accordo_Studio__c      accStudio   {get;set;}
    public boolean isError {get;set;}
    public boolean noItem {get;set;}
    public string msgErr, msgErr0, msgErr1;
    String idLv ;

    public AccordiStudio_CreaDaCliCoinv(){

    String idCc = Apexpages.currentPage().getParameters().get('idCc');
    idLv = Apexpages.currentPage().getParameters().get('idLv');
    isError = false;
    noItem = false;
    msgErr = '';


    if(idCc!=null && idLv!=null) {

        // Controllo se Progetto ha un AS attivo
        List<Z_Accordo_Studio__c> lAccStudio = [Select id, Name ,Z_Progetto__r.Name
                                                  from Z_Accordo_Studio__c
                                                 where Z_Progetto__c =: idLv
                                                   and Z_AS_InCorsoValidita__c = true ];

        if(lAccStudio.isEmpty()){
            system.debug('AAAAA - Nessun Accordo studio per il lavoro selezionato');
            // Carico il cliente Coinvolto
            List<Z_Clienti_Coinvolti__c> vClienteCoinv = [Select id, Name,
                                                                 Z_Account__c,
                                                                 Z_Progetto__c,
                                                                 Z_Progetto__r.Z_Mercato__c,
                                                                 Z_Progetto__r.Z_Settore_di_Mercato__c,
                                                                 Z_Progetto__r.Z_Indirizzo__c,
                                                                 Z_Progetto__r.Z_Citta__c,
                                                                 Z_Progetto__r.Z_CAP__c,
                                                                 Z_Progetto__r.Z_Provincia__c,
                                                                 Z_Progetto__r.Z_Nazione__c,
                                                                 Z_Progetto__r.PotenzialeBticino_SUM__c,
                                                                 Z_Progetto__r.AnnoUltimoOrdine__c,
                                                                 Z_Progetto__r.TrimestreUltimoOrdine__c,
                                                                 Z_Progetto__r.Z_Accordo_S_Tecnico__c
                                                            from Z_Clienti_Coinvolti__c
                                                           where id=: idCc];

                if(!vClienteCoinv.isEmpty()) {

                    clienteCC = vClienteCoinv[0];

                    if (!CheckAccS ( clienteCC.Z_Progetto__r.Z_Accordo_S_Tecnico__c)) {
                        system.debug('AAAAA - ATTRIBUTO PRESENZA ACCORDO SU PROGETTO NON DEFINITO');
                        isError = true;
                        msgErr  += 'Attributo Accordo Studio non definito sul progetto.';
                    }


                    // Verifico che il Valore del Totale Potenziale FTC inserito su Dati economici > 0
                    if (clienteCC.Z_Progetto__r.PotenzialeBticino_SUM__c <= 0) {
                        system.debug('AAAAA - Verificato Potenziale < 0');
                        isError = true;
                        msgErr  += ' Totale Potenziale FTC (somma di Dati econimici) = 0 ';
                    }

                    // Controllo la Data di Prevista Chiusura
										//integer aPrevC = integer.valueof(clienteCC.Z_Progetto__r.AnnoUltimoOrdine__c);
									  Integer aPrevC = clienteCC.Z_Progetto__r.AnnoUltimoOrdine__c!=null?Integer.ValueOf(clienteCC.Z_Progetto__r.AnnoUltimoOrdine__c):0;
          					integer annoCo = Date.today().Year();

                    if (aPrevC < annoCo ) {
                        system.debug('AAAAA - Anno NON CORRETTO');
                        isError = true;
                        msgErr  += ' - Anno Trimestre Previsto ultimo Ordine antecendete anno attuale o non compilato';
                    }

                    if (!isError) {
                        system.debug('AAAAA - CREO ACCORDO');
                        clienteCC = vClienteCoinv[0];
                        // Creao l'accordo
                        accStudio                   = new Z_Accordo_Studio__c();
                        accStudio.Z_Studio__c       = clienteCC.Z_Account__c;
                        accStudio.Z_Data_Accordo__c = date.today();
                        accStudio.Z_Progetto__c     = clienteCC.Z_Progetto__c;
                        accStudio.Z_Stato__c        = 'Bozza';
                        accStudio.Z_Corr_Max_Er__c  = 0;
                        //accStudio.Z_AS_Key__c     = accStudio.Z_Progetto__c + '|' + accStudio.Z_Data_Accordo__c.Year();

                        // Imposto la percentuale in base al Potenziale Gruppo
                        setPercStd ( accStudio, clienteCC );
                    } else
                    {
                        isError = true;
                        systemMessage.messageWarning('Non é possibile creare accordo per la mancanza delle seguenti informazioni: ' + msgErr );
                    }
                } //if(!vClienteCoinv.isEmpty())
            } else
            {
                //system.debug('Accordo studio esistente');
                isError = true;
                systemMessage.messageWarning('Accordo Studio già presente per il lavoro: ' + lAccStudio[0].Z_Progetto__r.Name);
            } //if(lAccStudio.isEmpty())
        } //if(idCc!=null && idLv!=null)
    }

    public PageReference insertAccordo(){

        PageReference retPage;

        try{
                system.debug('### MIRKO:: Try');
                if(accStudio != null) {
                    system.debug('### MIRKO:: Creazione Accordo');
                    insert accStudio;
                    retPage = new PageReference('/'+accStudio.id+'/e?retURL=/'+accStudio.Id);
                }
        }catch(Exception e){
            isError = true;
            system.debug('### MIRKO:: Eccezione errore in creazione');
            SystemMessage.messageError(SystemMessage.getWellFormedMessage(e));
        }

        return retPage;
    }


    public PageReference back(){

        return new PageReference('/'+ idLv);
    }


    public boolean CheckAccS (String aSt) {

        boolean aSok = false;

        if (aSt == null)
            return aSok;

        List<String> aSselec = aSt.split(';');
        for(String AcS : aSselec ) {
            if ( AcS =='ACCORDO STUDIO TECNICO') {
                aSok = true;
            }
        }
        return aSok;
    }

    public void setPercStd ( Z_Accordo_Studio__c aSt, Z_Clienti_Coinvolti__c cCaS ) {
        system.debug('AAAA <= SETPERCSTD');

        system.debug('AAAA <= Potenziale Gruppo ' + cCaS.Z_Progetto__r.PotenzialeBticino_SUM__c );
        if (cCaS.Z_Progetto__r.PotenzialeBticino_SUM__c <= 100000) {
            system.debug('AAAA <= 100000');
            ast.Z_Percentuale_std__c = '5';
        }

        if (cCaS.Z_Progetto__r.PotenzialeBticino_SUM__c > 100000 && cCaS.Z_Progetto__r.PotenzialeBticino_SUM__c <= 200000) {
            system.debug('AAAA - 100000 - 200000');
            ast.Z_Percentuale_std__c = '4';
        }

        if (cCaS.Z_Progetto__r.PotenzialeBticino_SUM__c > 200000 && cCaS.Z_Progetto__r.PotenzialeBticino_SUM__c <= 300000) {
            system.debug('AAAA - 200000 - 300000');
            ast.Z_Percentuale_std__c = '3';
        }

        if (cCaS.Z_Progetto__r.PotenzialeBticino_SUM__c > 300000 ) {
            system.debug('AAAA - > 300000');
            ast.Z_Percentuale_std__c = '2';
        }
    }
}