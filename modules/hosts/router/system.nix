# The system level settings of the router: SSH, the user account and the
# packages of the system profile.
{ ... }:

{
  nixos.configurations.router.module = { lib, pkgs, ... }: {
    environment.systemPackages = with pkgs; [
      git
      acpi
      python3
      nodejs_24
      sysstat
      vim
    ];

    services.openssh = {
      enable = true;
      settings = {
        PasswordAuthentication = false;
      };
    };
    networking.firewall.enable = false;

    services.fwupd.enable = true;

    users.users.stevijo = {
      extraGroups = [ "video" "docker" ];
      openssh.authorizedKeys.keys = [
        "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABgQDjWdP6U52fsXF2aTjjgNjdHRKVdxZhw4pWgOyKSSlVKRxBYP3t8ggLvqAwxRIAXob1st2YBjzR8vk/XIMBWWIq8xJtqnAOlIaR477RWLnad6h+SN6C3ynPwUTmjD0XVAEYfLFmmJEpQNrjBUmAN0fmw27s5E8861vXcq7SPxaIkNJCC/Va75Elcx9I33sMWhRS7L6PmgSp7BNSPLMWAW+jHEmu7UMQFmPf7R/+ZT5BvcAjmFfopUIPblcV6Bk3Al3MPQTk4HbpsWiROMz7KBDnv2L9CTmpoLvdLQnkaFM645/0Kl7aOzC9oMGvgPxikLBl7Z+aifqtCgBun5rXlJsoLOGJTvm/Q8kJmSifu3zcOiOpHP8MJsLpv0c72luhX8cFzNsMvQDFx0rY1crDs9+C9zx7OUztl7GUv3bpeQy9hx/uyfDzaUoZXavFvOcvUM3rL+xF2qz+uj+gi9LEOCqXaXGhj0Zmqp6+1VqQvKoyx9TLEQRSrEjSJ6GvKLb7W3c= stevijo@proxmox"
        "ssh-mldsa44-ed25519 AAAAE3NzaC1tbGRzYTQ0LWVkMjU1MTkAAAVAZflKyDA3+rKArNstcdjAV7FNo1Ct0GDSLU5juQoesxPcutUsLuvXWN5F2ZfPtkPL6ibIve61Zay+yBoC4C2cU9ZPi14hRzi8+lmq3UXyNdnwargFqfWRcSsnZim7xWMX7b3Cb55EROJMNlYEw4eG/ZMYM99GxVsawcPpqaiMdbfyPoUlPOjRBb8k09Q3GZPiqIowtUBN4OoyhrJGfIY74VxY77sEZA/DHlxh7BUq7nYs9h3s6cJIk9U4lHHIfQfZysXhhEh0SXczEG3cOsONEYOHzFpHrbfdX20lXWEdJNr3MEtr529XbrYvs1FbFkE3w+QmXw6TcX2H35c/RgzNKym3YvR2q2xqoGlk8PehfNpDGuzqxHoAdXRSWfPwAPMywQa3fVDTaXGnuOZBwIfZEiST6winShGYQqoANP/HXepKPb7K9ByRR5/qHXtyPpLP71Q0D3llZhH91sp4KAf6azjcG9sXwXK6iQxDzsZzR3jKC6yL0mAZ35MMKFYNwGCBpqJiUopqz89BT8thE5LCKwVxYIY3HRnDd7AS5LRuB6epyLlkcuEBrNggpHjOcyUtlDSH9GWydUcH3ICZ6XA0bp1i/tL6Ky2R56S2lXXz52XIg4F1YkCC0wTgTFv0qeoqz+lmEzqYy6gyhVvKkLTjVtA87CD5qUgFvdxD90Ej/WIPTDH4Xxjq1TC1je9wXJfZ2crB0Fc/q/T9oiYmI+bGKA6mqXjedro8Yn3T0nsR1qJyEzuYZ8k+PSwKQioGpGGNv7K6gDoN2l90hZTAvha/1/a3KBZypo7uXS/ytPo2PC9t5MqlanMLCcjK9hiBo5kAoQACAYh0x6buaVm8i94HjIkcGcIN8wD0ShqIY4ssZZkXDOPgeoF+tFV+T7bXaNgiCo6PuiillNGKslZgHHMFKWAvApTj7zwtV0yQCzLgkWMfv5wRwAR8pf0gGRia8XO8roz8yJrjEBht2rHtVmW1MAtaJrlkEI206LKOYm91qgMbU9LZbwgvBQkwjNPB7UtldVW4e5ezQxiYzv/Ru3jAOBy3hbmhfXA7m6NShFU3GYVhtha+JQ8Hf3JH8lHk+4x7PdwE9UilBG/CWGeMoKSnDpHFg99NhpffaM71kJ46a2XCi75T1eHDKleODJCxJaeN92YU2v+yQTnxqhHgmrHbJkIPnVS+reuvOZS01wgx+Kc3Uux5583HfDz7QcQZiUfrAWHxhzz79X5aia2XPzkaxhTNkD3b+nh8hGqax5pUXCF+DZ8xWNP6NzisYRR2N5yvPEqzkX69ClUWhEhjcrZOlgpqCcNoNG1q25WYnSgNYkMuO4rlxq0RF1RIt7j8kuXGyKI4yUvudDZfOXIyS+GWulOExZcG+k3dgKSAvyINQTFRKOgp9gNPbmTlnYdQhMyYyS2NEUjhNalBUtwgnhzrlRnWzt84LUuiIVvs8EpcxSYkvaDlU61EKN0VhVMiF1TVdSeqhlU5N4wv7LNPAAFfKAfoah5wqeZL/NInmNaM4sWtIN4HKTLzprfrR05BF+4MP5Z9xlu9oFa4PDluukUOAmynDIWYjmLc5TcqrjlRUf7Dr8EB5rUnwQXW3vkIwGrRn24DCwz5o1gKoNYU9S5lRGkGL6Owx6uHeRZLWr41G1uBWvBHk4qVgHNEXhSqmcNj6E9jBME7Y6639q9kBkPND7D0K8iwQyiGbxLR9Hd5igBYXWfU6+JhnW6a0Hc9oSDCIE4l8E8bXeUL8v+LunjZ8Exm11356cK4rmZkKHmVYiHJSkAQoPJGQrPXxDPZwofg stevijo@ally"
        "ssh-mldsa44-ed25519 AAAAE3NzaC1tbGRzYTQ0LWVkMjU1MTkAAAVALwarMcIWfYP1mjmDHSDDv5zEWwRK5HSn2CQuGtQN0hzUqVfYzQjtdyECO3fUe3pYMV6xNyfEvazslmXbnEhPXBwLI12NZavCxfjJkdOylBHWgeQUiTZaEgcQWb/+HCYVNRBtgsvauEdqoXJwDSJ4ZrkLHq0VeQRXmTabvjugc0ZWFYBVpJ1bi5zeTjL7JnClR/1lvX/uKRLBJghCNsLMtpSMsH/q9euTL+3co7LtqjEAKTc4AIurLgTIPP8WDY5CyCKlyuPLtGNhStovHAAjWhVsyu+nGW5xW4V7ZOfXVMOEKKSDtoPUlDu/uDnn6aneKCDXykbO0bgbkkxqIGVFIvYvKIfcQdRxhV/AfudRnEK0iODB2B4MfI27tOdMTbm1pS6/fYMMvGhaKkGBRymYO3dREF4Ndw86iHYe09e1mF31VCKaba9t1q1fqhF1SrHu6Jc6eDB9GhU2PqQpOdvJvQZ8As3dUxrW/s9meSmUQTLWLdEZuOYk+AAH8uj7lISKR+9Jmw55a0rmXmSAAbQ49+ii18DBJgWpilBIWjnmwjfrlzX8efzeW/vv5VxsG3307H8yGX+cjR4+1laB3iT/KEQxQOkFsyfcDOTAUFlWP8xww1PR0Y9AZ9u/f5MN3ACRrSu+cvovRIH2snRe7lv2UFUfqxKrXqXCZDIrdww8aU8Z9Jxg95qBnLxlZjdcRFW/CDrTlPVVFUZb63cnqAwfkvt83iplrfV+3BV9CU7zNCXFaEvRkioWnMNQP+AXQAfY8J52EvCkeEqnDwb0BsXEzWrQRuoIRTxRynI/SerzTRfqkIsMlh2MjBVyQuA5t6eKplPvhlhw5T1pXZzOTZzirNF6OnDU2Pn6XdOVtXGB8BWNyntfoWUkZGz4yLW3K5ilMNmNvJlxaADNSXEb/geqYgGfb4oWleXYhFPMeXbe++QNZCtwML/+awJ4vCA71rktqdlthnN9ctR89XoLucCpKZQUhOXzWK47viDXHMPV2EtjiiHZrJTUO97NYRhY5DXtjAColkewaY7udOPt+48i0uxE3hqjLmnc20Ci8z+HXih7Magaf0lYlli9d/RagQ22CKML+5edJUlE3tL76fsAWkl7nMwwkUopgrehB0w3cqTFyij9gqLijkf6RzAiB3/exGtdbzYxJaQJwkI0GV2I5KlYAswJnlMeky6iLIGHiOmgWq127f0pGsk0mhLxuGOjsFEAj9/Phik4cOdqO4S9YyN3imNRrNgPwZU7VctfA9WR2IFvCiMBJkYVX0Zo8ViAFOY3tkdcLOHIHNTrmk2f1kLkkQqqGZRKX0Szjv/67dnPgKRqSytGwrhkMdx6GRedrNslOUoPr2+rafYfqm2cONQXd7ryY51xG6nk/sNEwoGl/ymNT9/FYWx1+O9TZXOFnArrWnjhvUeQeJZg5Xe8kNbXifVzQKQDsaZBF/HvQkJslwpLyQ4qdrrgyyr5kwJrWuUE8dCRig9bEH2gvJTTQ3tc73Pt8QCG4oSbEuik/IRblfmUbN4x8KvGf9oWf4kETBsfAW25O5LkgDM6Q7rZdSwrjQMImvcLOY6BdlNVSJy9zTAB/t/wD/7RTfrUFNTWZut1IOmHXXP2L7O5+q+m1HsAKRUrFk5TjH59jdpNNYMkDudb6UO1K0+YNXB+Q7j2Jsn+AhLrPOoSjCYAXtRa33pjxWZheGYedznzh8HA1RZ+58no3bJqoyJsBiNdM7Z0vmCXCoY6wdXCRwUuXLNznBHBfEG+f3IXcvCPyh0IHSFnGhvVTpM7TKVd2y6dS/FA stevijo@stevijo-laptop"
        "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAACAQCnWGktfmeCn4U62QlukblZCwSz+DAeiJlRH4RuwcA/8BayMTJsJvFbbzscEVhnDtqpnY9JifM2EkAIT2XAw/+xPwLUNodmjmueMsACa/sZwjeCOW8sdCVeuQvQKly3IiI++/ZbFpevl56KqFlTYxVb2Q3P2NdAIBoLflVsGsn4v8xhB8W2IdenVkn4qgc0NestbrZc4oguhR9sb1ueGUxSaaBzQW12SZROe9q2SdcaEitpR0vapwMwMASonr7+If9YoXW579I0kve+VQ86n7rR183B92Ja5HAaQ9IvVNrqN8N19k81Gk32MFiqOfA3MjYLqClFM8Z70xpOHZY9lm/HGMCx2iyGjvJIo8hIZ0kAoggSZLpZ/InI+e8fXL1r6hPfRymc4iXcP2V0uwBpGYXzGGkzlnumytI+Ldcph3Weuew/rVxzvXGMr8HkaGNSi8hm3+iLgLa0fVcIiWlgLJJEr7NwkQplP/sN8e3fr9vHP4fVytG9u/08Bf7lFI6suiBM2CuFUB7FwXXrVDADedC8xpbACSacnuyAmLm46ZPljup0X7JNHo/hl4vGoN6FW9lULgN6Ra+nzPkDIs6/do+e0xOphwEiJiQZyJv/ba8rmcF2VJvsVJtMy1QYtuCgwNp+yxVUqlRX8ngyIzr9mETjU9Rs76o9pvQ8khoPIVW5iw== stefan.mayer@G56K599LK7"
      ];
    };
    security.sudo.extraRules = [
      {
        users = [ "stevijo" ];
        commands = [
          {
            command = "ALL";
            options = [ "NOPASSWD" ]; # "SETENV" # Adding the following could be a good idea
          }
        ];
      }
    ];
  };
}
