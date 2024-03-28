/*
	Classe di test: TEST_SelezionaDettagliStampaPRG
*/
public class SelezionaDettagliStampaPRG {

    public String                        idPRG{get; set;}
    public List<elenchiCorrelati>        elCorr{get; set;}
    public Integer                       cont_elCorr{get; set;}
    public String                        nomeElCorr{get; set;}
    public String                        nomeElCorrTot{get; set;}

    public SelezionaDettagliStampaPRG(apexPages.StandardController stdctrl)
    {
        try {
            //idPRG = ApexPages.currentPage().getParameters().get('id');
            idPRG = stdctrl.getId();
            elCorr = New List <elenchiCorrelati>();
            getElCorr();
        } catch(Exception e) {
            SystemMessage.controllerError('SelezionaDettagliStampaPRG', e);
        }
    }

    public List<elenchiCorrelati> getElCorr() {
        /*elCorr.add(new elenchiCorrelati(false,'Contributi Team Azione',false));
        elCorr.add(new elenchiCorrelati(false,'Vendor List',false));
        elCorr.add(new elenchiCorrelati(false,'Base Offerta',false));
        elCorr.add(new elenchiCorrelati(false,'Previsioni di Fatturato',false));
        elCorr.add(new elenchiCorrelati(false,'Risultati',false));
        elCorr.add(new elenchiCorrelati(false,'Preventivo',false));*/
        elCorr.add(new elenchiCorrelati(false,'Note',false));
        elCorr.add(new elenchiCorrelati(false,'Dati economici',false));
        return elCorr;
    }

    public PageReference print() {
        try{
            // Ricavo gli elenchi correlati selezionati
            if (cont_elCorr == null) cont_elCorr = 0;
            nomeElCorr = '';
            for(elenchiCorrelati elC: elCorr)
            {
                cont_elCorr = cont_elCorr + 1;
                if(elC.flag == true) {
                    /*
                    if(cont_elCorr == 1)    nomeElCorr = nomeElCorr + '&pContrTA=true';
                    if(cont_elCorr == 2)    nomeElCorr = nomeElCorr + '&pVL=true';
                    if(cont_elCorr == 3)    nomeElCorr = nomeElCorr + '&BaseOff=true';
                    if(cont_elCorr == 4)    nomeElCorr = nomeElCorr + '&PrevFatt=true';
                    if(cont_elCorr == 5)    nomeElCorr = nomeElCorr + '&Ris=true';
                    if(cont_elCorr == 6)    nomeElCorr = nomeElCorr + '&Prev=true';
                    if(cont_elCorr == 7)    nomeElCorr = nomeElCorr + '&Note=true';
                    if(cont_elCorr == 8)    nomeElCorr = nomeElCorr + '&potenziali=true';
                    */
                    if(cont_elCorr == 1)    nomeElCorr = nomeElCorr + '&Note=true';
                    if(cont_elCorr == 2)    nomeElCorr = nomeElCorr + '&potenziali=true';
                }
            }

            nomeElCorrTot = nomeElCorr;
            PageReference page = new PageReference('/apex/PrintPrg?idPRG='+idPRG+'&'+nomeElCorrTot);
            page.setRedirect(true);
            return page;

        } catch(Exception e) {
            return SystemMessage.controllerError('Print', e);
        }
    }

    public PageReference cancel() {
        PageReference page = new PageReference('/'+idPRG);
        page.setRedirect(true);
        return page;
    }

    public class elenchiCorrelati {
        public Boolean flag {get;set;}
        public String elencoCorrelato {get;set;}
        public Boolean descNote {get;set;}

        public elenchiCorrelati(Boolean flag,String elencoCorrelato,Boolean descNote) {
            this.flag = flag;
            this.elencoCorrelato = elencoCorrelato;
            this.descNote = descNote;
        }
    }
}