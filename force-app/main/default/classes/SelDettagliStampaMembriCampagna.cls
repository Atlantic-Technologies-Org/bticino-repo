public class SelDettagliStampaMembriCampagna {

    public String                   idCORSO {get;set;} 
    public List<statiMembri>        statiM {get;set;} 
    public Integer                  cont_stati {get;set;}  
    public String                   nomeStati {get;set;}
    public String                   nomeStatiTot {get;set;}
    public Boolean                  pranzo {get;set;}
    
    public SelDettagliStampaMembriCampagna (apexPages.StandardController stdctrl) {
        try {
            idCORSO = stdctrl.getId();
            statiM = New List<statiMembri>();
            getElStati();
        } catch(Exception e) {
            SystemMessage.controllerError('SelDettagliStampaMembriCampagna', e);
        }
    }

    public PageReference print() {
        try{
            // Ricavo gli stati selezionati
            if (cont_stati == null) cont_stati = 0;
            nomeStati = '';
            for(statiMembri sm : statiM)
            {
                cont_stati = cont_stati + 1;
                if(sm.flag == true) {
                    if(cont_stati == 1)    nomeStati = nomeStati + '&Invitato=true';
                    if(cont_stati == 2)    nomeStati = nomeStati + '&Iscrizione=true';
                    if(cont_stati == 3)    nomeStati = nomeStati + '&Partecipazione=true';
                }
            }
            
            nomeStatiTot = nomeStati;
            PageReference page = new PageReference('/apex/PrintMembriCorsi?idCORSO='+idCORSO+'&'+nomeStatiTot+'&pranzo='+pranzo); 
            page.setRedirect(true);
            return page;
            
        } catch(Exception e) {
            return SystemMessage.controllerError('PrintMembriCorsi', e);
        } 
    }

    public PageReference cancel() {   
        PageReference page = new PageReference('/'+idCORSO);
        page.setRedirect(true);  
        return page;
    }

    public List<statiMembri> getElStati() {        
        statiM.add(new statiMembri(false,'Invitato'));
        statiM.add(new statiMembri(false,'Iscrizione'));
        statiM.add(new statiMembri(false,'Partecipazione'));
        return statiM;
    }
    
    public class statiMembri {
        public Boolean flag {get;set;}
        public String stato {get;set;}
        
        public statiMembri (Boolean flag,String stato) {
            this.flag = flag;
            this.stato= stato;
        }
    }
}