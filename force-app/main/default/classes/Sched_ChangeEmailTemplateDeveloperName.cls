/**
 * Created by mmarinelli on 21/09/2020.
 */

global class Sched_ChangeEmailTemplateDeveloperName implements Schedulable {
    global void execute(SchedulableContext sc) {
        Batch_ChangeEmailTemplateDeveloperName b = new Batch_ChangeEmailTemplateDeveloperName();
        Database.executeBatch(b);

    }
}