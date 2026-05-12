/**
 * Invocable Apex action for grounding prompt templates.
 */
public with sharing class PromptGroundingInvocable {

    @InvocableMethod(
        label='Ground Prompt Template'
        description='Grounds a prompt template with Account context'
        category='AI and Prompt Templates'
    )
    public static List<Response> execute(List<Request> requests) {
        List<Response> responses = new List<Response>();

        // Collect all Account Ids
        Set<Id> accountIds = new Set<Id>();
        for (Request req : requests) {
            if (req.relatedEntity != null && req.relatedEntity.Id != null) {
                accountIds.add(req.relatedEntity.Id);
            }
        }

        // Query Contacts with related Tasks and Events
        Map<Id, List<Contact>> contactsByAccountId = new Map<Id, List<Contact>>();
        if (!accountIds.isEmpty()) {
            List<Contact> contacts = [
                SELECT Id, Name, AccountId,
                    (SELECT Id, Subject, ActivityDate FROM Tasks ORDER BY ActivityDate DESC LIMIT 5),
                    (SELECT Id, Subject, StartDateTime FROM Events ORDER BY StartDateTime DESC LIMIT 5)
                FROM Contact
                WHERE AccountId IN :accountIds
                WITH USER_MODE
            ];

            for (Contact c : contacts) {
                if (!contactsByAccountId.containsKey(c.AccountId)) {
                    contactsByAccountId.put(c.AccountId, new List<Contact>());
                }
                contactsByAccountId.get(c.AccountId).add(c);
            }
        }

        // Build responses
        for (Request req : requests) {
            Response res = new Response();
            
            if (req.relatedEntity == null || req.relatedEntity.Id == null) {
                res.prompt = '';
            } else {
                String prompt = 'Account: ' + req.relatedEntity.Name + '\n\n';
                List<Contact> contacts = contactsByAccountId.get(req.relatedEntity.Id);
                
                if (contacts != null && !contacts.isEmpty()) {
                    prompt += 'Contacts and Activities:\n';
                    for (Contact c : contacts) {
                        prompt += '- ' + c.Name + '\n';
                        
                        if (!c.Tasks.isEmpty()) {
                            prompt += '  Tasks:\n';
                            for (Task t : c.Tasks) {
                                prompt += '    * ' + t.Subject + ' (' + t.ActivityDate + ')\n';
                            }
                        }
                        
                        if (!c.Events.isEmpty()) {
                            prompt += '  Events:\n';
                            for (Event e : c.Events) {
                                prompt += '    * ' + e.Subject + ' (' + e.StartDateTime.format() + ')\n';
                            }
                        }
                    }
                } else {
                    prompt += 'No contacts found.';
                }
                
                res.prompt = prompt;
            }
            
            responses.add(res);
        }

        return responses;
    }

    public class Request {
        @InvocableVariable
        public Account relatedEntity;
    }

    public class Response {
        @InvocableVariable
        public String prompt;
    }
}
