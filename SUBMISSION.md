# Workshop 2 submission

Fill in every line marked `ANSWER:` (one to four sentences each). Write the answer on the same line, right after `ANSWER:`; for pasted output, add a short summary there and paste the output below. Push before the start of the week 8 session.

## Setup

- Path used (azure, or tests only if you have no working Azure subscription): ANSWER:

## Part A - the image

1. Paste the last lines of `make image` (the image ID). How long did the build take? Why must the `waagent -deprovision+user` step run last?
   ANSWER:

2. Your instances get no `custom_data` and have no outbound internet access. Why do they still serve the site? Give one advantage and one drawback of baking everything into the image.
   ANSWER:

## Part C - high availability

3. Paste 10 lines of `make hammer`. How many different instances answer, and in which zones are they (`az vmss list-instances ... --query "[].{name:name, zone:zones[0]}" -o table`)?
   ANSWER:

4. The pass test: with `make hammer` running, you ran `make kill-one`. Paste the hammer lines around the deletion. Did any request fail? What does the next `make plan` propose, and why?
   ANSWER:

## Part E - a new image, without downtime

5. You built `img-cao-web-v2` and set `image_name` to it. What did `make plan` show for the scale set? While `make apply` ran, what did `make hammer` print? (If you skipped Part E, explain what the `rolling_upgrade_policy` would do.)
   ANSWER:

6. Name one thing in your design that is still a single point of failure, and how you would remove it.
   ANSWER:

## Cleanup

- `make destroy` done, `rg-cao-ws2-...` gone, images and state storage kept (yes/no): ANSWER:
